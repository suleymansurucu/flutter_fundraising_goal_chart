import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';
import 'package:flutter_fundraising_goal_chart/models/chart_data.dart';

/// A problem whose message can be shown to the user as is.
class UserFacingException implements Exception {
  const UserFacingException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Data layout:
/// - `users/{uid}/fundraiser/{id}` and its `donations`: private to the owner.
/// - `publicCharts/{id}`: what link viewers see, only while sharing is on.
class CampaignRepository {
  CampaignRepository(this._db);
  final FirebaseFirestore _db;

  static const _batchSize = 400;

  CollectionReference<Map<String, dynamic>> _campaigns(String uid) =>
      _db.collection('users').doc(uid).collection('fundraiser');
  CollectionReference<Map<String, dynamic>> _donations(String uid, String id) =>
      _campaigns(uid).doc(id).collection('donations');
  DocumentReference<Map<String, dynamic>> _public(String id) =>
      _db.collection('publicCharts').doc(id);

  String newId(String uid) => _campaigns(uid).doc().id;

  Stream<List<Campaign>> watchCampaigns(String uid) =>
      _campaigns(uid).snapshots().map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            Campaign.fromMap(doc.id, uid, doc.data()),
        ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
      );

  Stream<Campaign?> watchCampaign(String uid, String id) => _campaigns(uid)
      .doc(id)
      .snapshots()
      .map(
        (doc) => doc.exists ? Campaign.fromMap(doc.id, uid, doc.data()!) : null,
      );

  Stream<List<Donation>> watchDonations(String uid, String id) =>
      _donations(uid, id)
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map(
            (s) => [
              for (final doc in s.docs) Donation.fromMap(doc.id, doc.data()),
            ],
          );

  Stream<ChartData?> watchPublicChart(String id) => _public(id).snapshots().map(
    (doc) => doc.exists ? ChartData.fromMap(doc.data()!) : null,
  );

  /// Uses an aggregate query, so a list of campaigns stays cheap to open.
  Future<({double raised, int count})> totals(String uid, String id) async {
    final result = await _donations(
      uid,
      id,
    ).aggregate(count(), sum('donationAmount')).get();
    return (
      raised: result.getSum('donationAmount') ?? 0,
      count: result.count ?? 0,
    );
  }

  Future<List<Donation>> _allDonations(String uid, String id) async {
    final snapshot = await _donations(uid, id)
        .orderBy('timestamp', descending: true)
        .get(const GetOptions(source: Source.server));
    return [
      for (final doc in snapshot.docs) Donation.fromMap(doc.id, doc.data()),
    ];
  }

  Future<void> create(Campaign campaign) async {
    await _campaigns(campaign.ownerId).doc(campaign.id).set({
      ...campaign.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (campaign.isPublic) await _publish(campaign, const []);
  }

  /// [renames] maps old community names to new ones. Donations refer to their
  /// community by name, so they have to follow the change.
  Future<void> update(Campaign campaign, Map<String, String> renames) async {
    final uid = campaign.ownerId;
    var donations = await _allDonations(uid, campaign.id);
    final kept = campaign.communities.map((c) => c.name).toSet();
    final before = await _campaigns(uid).doc(campaign.id).get();
    final previous = Campaign.fromMap(
      campaign.id,
      uid,
      before.data() ?? {},
    ).communities.map((c) => c.name).toSet();

    for (final d in donations) {
      final name = renames[d.community] ?? d.community;
      if (previous.contains(d.community) && !kept.contains(name)) {
        throw UserFacingException(
          '"${d.community}" already has donations, so it cannot be removed. '
          'Delete its donations first, or rename it.',
        );
      }
    }

    final moved = [
      for (final d in donations)
        if ((renames[d.community] ?? d.community) != d.community) d,
    ];
    var batch = _db.batch()
      ..set(
        _campaigns(uid).doc(campaign.id),
        campaign.toMap(),
        SetOptions(merge: true),
      );
    var pending = 1;
    for (final d in moved) {
      batch.update(_donations(uid, campaign.id).doc(d.id), {
        'communityName': renames[d.community],
      });
      if (++pending == _batchSize) {
        await batch.commit();
        batch = _db.batch();
        pending = 0;
      }
    }
    if (pending > 0) await batch.commit();

    donations = [
      for (final d in donations)
        Donation(
          id: d.id,
          community: renames[d.community] ?? d.community,
          amount: d.amount,
          donorName: d.donorName,
          at: d.at,
        ),
    ];
    campaign.isPublic
        ? await _publish(campaign, donations)
        : await _unpublish(campaign.id);
  }

  Future<void> setPublic(Campaign campaign, bool isPublic) async {
    if (isPublic) {
      await _publish(
        campaign,
        await _allDonations(campaign.ownerId, campaign.id),
      );
    } else {
      await _unpublish(campaign.id);
    }
    await _campaigns(
      campaign.ownerId,
    ).doc(campaign.id).update({'isPublic': isPublic});
  }

  Future<void> _publish(Campaign campaign, List<Donation> donations) => _public(
    campaign.id,
  ).set(ChartData.fromCampaign(campaign, donations).toMap(campaign.ownerId));

  Future<void> _unpublish(String id) async {
    final ref = _public(id);
    if ((await ref.get()).exists) await ref.delete();
  }

  Future<void> addDonation(
    Campaign campaign, {
    required String community,
    required String donorName,
    required double amount,
  }) async {
    final ref = _donations(campaign.ownerId, campaign.id).doc();
    final donation = Donation(
      id: ref.id,
      community: community,
      amount: amount,
      donorName: donorName,
      at: DateTime.now(),
    );
    final data = donation.toMap(campaign.ownerId, campaign.id);
    if (!campaign.isPublic) return ref.set(data);
    await _db.runTransaction((tx) async {
      final public = await tx.get(_public(campaign.id));
      tx.set(ref, data);
      if (public.exists) {
        tx.set(
          public.reference,
          ChartData.fromMap(
            public.data()!,
          ).withDonation(donation).toMap(campaign.ownerId),
        );
      }
    });
  }

  Future<void> deleteDonation(Campaign campaign, Donation donation) async {
    final ref = _donations(campaign.ownerId, campaign.id).doc(donation.id);
    if (!campaign.isPublic) return ref.delete();
    await _db.runTransaction((tx) async {
      final current = await tx.get(ref);
      final public = await tx.get(_public(campaign.id));
      if (!current.exists) return;
      tx.delete(ref);
      if (public.exists) {
        tx.set(
          public.reference,
          ChartData.fromMap(
            public.data()!,
          ).withoutDonation(donation).toMap(campaign.ownerId),
        );
      }
    });
  }

  /// Firestore keeps subcollections when a document is deleted, so donor
  /// records are removed explicitly.
  Future<void> deleteCampaign(String uid, String id) async {
    await _unpublish(id);
    while (true) {
      final page = await _donations(uid, id).limit(_batchSize).get();
      if (page.docs.isEmpty) break;
      final batch = _db.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
    await _campaigns(uid).doc(id).delete();
  }

  Future<void> deleteEverything(String uid) async {
    final campaigns = await _campaigns(uid).get();
    for (final doc in campaigns.docs) {
      await deleteCampaign(uid, doc.id);
    }
    await _db.collection('users').doc(uid).delete();
  }
}
