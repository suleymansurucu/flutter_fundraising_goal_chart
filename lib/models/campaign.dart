import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_fundraising_goal_chart/core/money.dart';

/// [label] is the value stored in Firestore; [title] is what people see.
enum ChartType {
  ring('Pie Chart', 'Ring'),
  gauge('Gauge Chart', 'Gauge'),
  thermometer('Thermometer', 'Thermometer');

  const ChartType(this.label, this.title);
  final String label;
  final String title;

  static ChartType fromLabel(Object? label) =>
      values.firstWhere((t) => t.label == label, orElse: () => ring);
}

class Community {
  const Community({required this.name, required this.goal});
  final String name;
  final double goal;

  factory Community.fromMap(Map<String, dynamic> map) => Community(
    name: map['communityName'] as String? ?? '',
    goal: (map['communityGoal'] as num?)?.toDouble() ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'communityName': name,
    'communityGoal': goal,
  };
}

class Campaign {
  const Campaign({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.slogan,
    required this.currency,
    required this.showDonorNames,
    required this.showDonorAmounts,
    required this.chartType,
    required this.communities,
    required this.isPublic,
  });

  final String id;
  final String ownerId;
  final String name;
  final String slogan;
  final Currency currency;
  final bool showDonorNames;
  final bool showDonorAmounts;
  final ChartType chartType;
  final List<Community> communities;

  /// Whether anyone with the link can open the live chart.
  final bool isPublic;

  double get goal => communities.fold(0, (total, c) => total + c.goal);

  factory Campaign.fromMap(
    String id,
    String ownerId,
    Map<String, dynamic> map,
  ) => Campaign(
    id: id,
    ownerId: ownerId,
    name: map['uniqueName'] as String? ?? '',
    slogan: map['fundraisingSlogan'] as String? ?? '',
    currency: Currency.fromLabel(map['currency']),
    // Anything other than an explicit "Yes" keeps donor details hidden.
    showDonorNames: map['showDonorNames'] == 'Yes',
    showDonorAmounts: map['showDonorAmount'] == 'Yes',
    chartType: ChartType.fromLabel(map['goalChartType']),
    communities: [
      for (final item in map['communities'] as List<dynamic>? ?? const [])
        Community.fromMap(Map<String, dynamic>.from(item as Map)),
    ],
    isPublic: map['isPublic'] == true,
  );

  Map<String, dynamic> toMap() => {
    'userID': ownerId,
    'fundraisingID': id,
    'uniqueName': name,
    'fundraisingSlogan': slogan,
    'currency': currency.label,
    'showDonorNames': showDonorNames ? 'Yes' : 'No',
    'showDonorAmount': showDonorAmounts ? 'Yes' : 'No',
    'goalChartType': chartType.label,
    'communities': [for (final c in communities) c.toMap()],
    'isPublic': isPublic,
  };
}

class Donation {
  const Donation({
    required this.id,
    required this.community,
    required this.amount,
    required this.donorName,
    required this.at,
  });

  final String id;
  final String community;
  final double amount;
  final String donorName;
  final DateTime at;

  factory Donation.fromMap(String id, Map<String, dynamic> map) => Donation(
    id: id,
    community: map['communityName'] as String? ?? '',
    amount: (map['donationAmount'] as num?)?.toDouble() ?? 0,
    donorName: map['donorName'] as String? ?? '',
    at: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  Map<String, dynamic> toMap(String ownerId, String campaignId) => {
    'donationID': id,
    'userID': ownerId,
    'fundraisingID': campaignId,
    'communityName': community,
    'donationAmount': amount,
    'donorName': donorName,
    'timestamp': Timestamp.fromDate(at),
  };
}
