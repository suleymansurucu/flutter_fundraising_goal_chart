import 'package:characters/characters.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_fundraising_goal_chart/core/money.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';

class CommunityProgress {
  const CommunityProgress({
    required this.name,
    required this.goal,
    required this.raised,
  });
  final String name;
  final double goal;
  final double raised;
}

/// A donation as viewers may see it: the name is already masked and the amount
/// is null when the organizer chose to hide it.
class RecentDonation {
  const RecentDonation({
    required this.id,
    required this.name,
    required this.amount,
    required this.community,
    required this.at,
  });
  final String id;
  final String name;
  final double? amount;
  final String community;
  final DateTime at;
}

/// "Ayşe Yılmaz" becomes "A*** Y***".
String maskName(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .map((part) => '${part.characters.first.toUpperCase()}***')
    .join(' ');

/// Everything the live chart needs. Stored as one document in `publicCharts`,
/// so viewers never read the donor records themselves.
class ChartData {
  const ChartData({
    required this.title,
    required this.slogan,
    required this.currency,
    required this.chartType,
    required this.showDonorNames,
    required this.showDonorAmounts,
    required this.communities,
    required this.raised,
    required this.donationCount,
    required this.recent,
  });

  static const recentLimit = 30;

  final String title;
  final String slogan;
  final Currency currency;
  final ChartType chartType;
  final bool showDonorNames;
  final bool showDonorAmounts;
  final List<CommunityProgress> communities;
  final double raised;
  final int donationCount;
  final List<RecentDonation> recent;

  double get goal => communities.fold(0, (total, c) => total + c.goal);

  /// [donations] must be newest first.
  factory ChartData.fromCampaign(Campaign campaign, List<Donation> donations) {
    final byCommunity = <String, double>{};
    var raised = 0.0;
    for (final d in donations) {
      raised += d.amount;
      byCommunity[d.community] = (byCommunity[d.community] ?? 0) + d.amount;
    }
    return ChartData(
      title: campaign.name,
      slogan: campaign.slogan,
      currency: campaign.currency,
      chartType: campaign.chartType,
      showDonorNames: campaign.showDonorNames,
      showDonorAmounts: campaign.showDonorAmounts,
      communities: [
        for (final c in campaign.communities)
          CommunityProgress(
            name: c.name,
            goal: c.goal,
            raised: byCommunity[c.name] ?? 0,
          ),
      ],
      raised: raised,
      donationCount: donations.length,
      recent: [
        for (final d in donations.take(recentLimit))
          _visible(d, campaign.showDonorNames, campaign.showDonorAmounts),
      ],
    );
  }

  static RecentDonation _visible(Donation d, bool names, bool amounts) =>
      RecentDonation(
        id: d.id,
        name: d.donorName.trim().isEmpty
            ? 'Anonymous'
            : names
            ? d.donorName
            : maskName(d.donorName),
        amount: amounts ? d.amount : null,
        community: d.community,
        at: d.at,
      );

  ChartData withDonation(Donation d) => _changed(
    community: d.community,
    delta: d.amount,
    countDelta: 1,
    recent: [
      _visible(d, showDonorNames, showDonorAmounts),
      ...recent,
    ].take(recentLimit).toList(),
  );

  ChartData withoutDonation(Donation d) => _changed(
    community: d.community,
    delta: -d.amount,
    countDelta: -1,
    recent: recent.where((r) => r.id != d.id).toList(),
  );

  ChartData _changed({
    required String community,
    required double delta,
    required int countDelta,
    required List<RecentDonation> recent,
  }) => ChartData(
    title: title,
    slogan: slogan,
    currency: currency,
    chartType: chartType,
    showDonorNames: showDonorNames,
    showDonorAmounts: showDonorAmounts,
    communities: [
      for (final c in communities)
        c.name == community
            ? CommunityProgress(
                name: c.name,
                goal: c.goal,
                raised: _add(c.raised, delta),
              )
            : c,
    ],
    raised: _add(raised, delta),
    donationCount: donationCount + countDelta < 0
        ? 0
        : donationCount + countDelta,
    recent: recent,
  );

  // Rounds to cents so repeated additions do not drift.
  static double _add(double a, double b) {
    final sum = ((a + b) * 100).round() / 100;
    return sum < 0 ? 0 : sum;
  }

  factory ChartData.fromMap(Map<String, dynamic> map) => ChartData(
    title: map['title'] as String? ?? '',
    slogan: map['slogan'] as String? ?? '',
    currency: Currency.fromLabel(map['currency']),
    chartType: ChartType.fromLabel(map['chartType']),
    showDonorNames: map['showDonorNames'] == true,
    showDonorAmounts: map['showDonorAmounts'] == true,
    communities: [
      for (final item in map['communities'] as List<dynamic>? ?? const [])
        CommunityProgress(
          name: (item as Map)['name'] as String? ?? '',
          goal: (item['goal'] as num?)?.toDouble() ?? 0,
          raised: (item['raised'] as num?)?.toDouble() ?? 0,
        ),
    ],
    raised: (map['raised'] as num?)?.toDouble() ?? 0,
    donationCount: (map['donationCount'] as num?)?.toInt() ?? 0,
    recent: [
      for (final item in map['recent'] as List<dynamic>? ?? const [])
        RecentDonation(
          id: (item as Map)['id'] as String? ?? '',
          name: item['name'] as String? ?? '',
          amount: (item['amount'] as num?)?.toDouble(),
          community: item['community'] as String? ?? '',
          at: (item['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
        ),
    ],
  );

  Map<String, dynamic> toMap(String ownerId) => {
    'ownerID': ownerId,
    'title': title,
    'slogan': slogan,
    'currency': currency.label,
    'chartType': chartType.label,
    'showDonorNames': showDonorNames,
    'showDonorAmounts': showDonorAmounts,
    'communities': [
      for (final c in communities)
        {'name': c.name, 'goal': c.goal, 'raised': c.raised},
    ],
    'raised': raised,
    'donationCount': donationCount,
    'recent': [
      for (final r in recent)
        {
          'id': r.id,
          'name': r.name,
          if (r.amount != null) 'amount': r.amount,
          'community': r.community,
          'at': Timestamp.fromDate(r.at),
        },
    ],
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
