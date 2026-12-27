import 'package:flutter_fundraising_goal_chart/core/csv.dart';
import 'package:flutter_fundraising_goal_chart/core/money.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';
import 'package:flutter_fundraising_goal_chart/models/chart_data.dart';
import 'package:flutter_fundraising_goal_chart/widgets/progress_graphic.dart';
import 'package:flutter_test/flutter_test.dart';

Campaign campaign({bool names = false, bool amounts = true}) => Campaign(
  id: 'c1',
  ownerId: 'u1',
  name: 'School roof',
  slogan: '',
  currency: Currency.euro,
  showDonorNames: names,
  showDonorAmounts: amounts,
  chartType: ChartType.thermometer,
  communities: const [
    Community(name: 'North', goal: 100),
    Community(name: 'South', goal: 300),
  ],
  isPublic: true,
);

Donation donation(
  String id,
  double amount, {
  String name = 'Ayşe Yılmaz',
  String community = 'North',
}) => Donation(
  id: id,
  community: community,
  amount: amount,
  donorName: name,
  at: DateTime(2026, 1, 1),
);

void main() {
  test('adds up totals per community', () {
    final data = ChartData.fromCampaign(campaign(), [
      donation('1', 50),
      donation('2', 30, community: 'South'),
    ]);
    expect(data.raised, 80);
    expect(data.goal, 400);
    expect(data.communities.map((c) => c.raised), [50, 30]);
  });

  test('hidden names and amounts never reach the public document', () {
    final map = ChartData.fromCampaign(campaign(amounts: false), [
      donation('1', 50),
    ]).toMap('u1');
    expect(map['recent'].single['name'], 'A*** Y***');
    expect(map['recent'].single.containsKey('amount'), isFalse);
    expect(map.toString(), isNot(contains('Yılmaz')));
  });

  test('shows names only when chosen, and labels anonymous gifts', () {
    final data = ChartData.fromCampaign(campaign(names: true), [
      donation('1', 5),
      donation('2', 5, name: ' '),
    ]);
    expect(data.recent.map((r) => r.name), ['Ayşe Yılmaz', 'Anonymous']);
  });

  test('adding and removing a donation matches a full recount', () {
    final a = donation('1', 0.1), b = donation('2', 0.2);
    var data = ChartData.fromCampaign(campaign(), [a]).withDonation(b);
    expect(data.raised, 0.3);
    expect(data.recent.map((r) => r.id), ['2', '1']);
    data = data.withoutDonation(a);
    expect(data.raised, 0.2);
    expect(data.donationCount, 1);
    expect(data.recent.single.id, '2');
  });

  test('reads campaigns saved by the previous version', () {
    final old = Campaign.fromMap('c', 'u', {
      'uniqueName': 'Old',
      'showDonorNames': 'Yes',
      'goalChartType': 'Gauge Chart',
      'communities': [
        {'communityName': 'A', 'communityGoal': 100},
      ],
    });
    expect(old.goal, 100);
    expect(old.showDonorNames, isTrue);
    expect(old.chartType, ChartType.gauge);
    expect(old.isPublic, isFalse);
  });

  test('never rounds progress up to 100%', () {
    expect(percentLabel(9999, 10000), '99.9%');
    expect(percentLabel(64, 100), '64%');
    expect(percentLabel(150, 100), '150%');
    expect(percentLabel(5, 0), '0%');
  });

  test('CSV escapes quotes and defuses formulas', () {
    final csv = donationsToCsv([donation('1', 5, name: '=1+1 "x"')]);
    expect(csv, contains('"\'=1+1 ""x"""'));
  });
}
