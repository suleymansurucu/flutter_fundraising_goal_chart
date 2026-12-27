import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/core/money.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';
import 'package:flutter_fundraising_goal_chart/models/chart_data.dart';
import 'package:flutter_fundraising_goal_chart/widgets/chart_view.dart';
import 'package:flutter_test/flutter_test.dart';

ChartData data(ChartType type) => ChartData(
  title: 'A long campaign title that has to wrap on small screens',
  slogan: 'Together for the school',
  currency: Currency.turkishLira,
  chartType: type,
  showDonorNames: false,
  showDonorAmounts: true,
  communities: const [
    CommunityProgress(name: 'North', goal: 100, raised: 100),
    CommunityProgress(name: 'South', goal: 100, raised: 20),
  ],
  raised: 120,
  donationCount: 30,
  recent: [
    for (var i = 0; i < 30; i++)
      RecentDonation(
        id: '$i',
        name: 'A*** Y***',
        amount: 4,
        community: i.isEven ? 'North' : 'South',
        at: DateTime(2026),
      ),
  ],
);

void main() {
  // Overflow on any of these sizes fails the test.
  for (final size in const [
    Size(360, 640),
    Size(1024, 600),
    Size(1920, 1080),
    Size(3840, 2160),
  ]) {
    for (final type in ChartType.values) {
      testWidgets('${type.title} fits $size', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ChartView(data: data(type))),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('₺120'), findsOneWidget);
        await tester.ensureVisible(find.text('North'));
        await tester.tap(find.text('North'));
        await tester.pumpAndSettle();
        expect(find.text('₺100'), findsOneWidget);
        expect(find.text('Goal reached. Thank you!'), findsOneWidget);
      });
    }
  }
}
