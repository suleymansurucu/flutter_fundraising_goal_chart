import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/models/chart_data.dart';
import 'package:flutter_fundraising_goal_chart/widgets/progress_graphic.dart';

/// The full-page live chart, readable on a phone and from the back of a hall.
class ChartView extends StatefulWidget {
  const ChartView({super.key, required this.data});
  final ChartData data;

  @override
  State<ChartView> createState() => _ChartViewState();
}

class _ChartViewState extends State<ChartView> {
  String? _community;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final selected = data.communities
        .where((c) => c.name == _community)
        .firstOrNull;
    final raised = selected?.raised ?? data.raised;
    final goal = selected?.goal ?? data.goal;
    final recent = selected == null
        ? data.recent
        : data.recent.where((r) => r.community == selected.name).toList();

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 860;
        // Projectors and TVs get larger type.
        final scale = wide
            ? math.min(box.maxWidth / 1280, box.maxHeight / 720).clamp(.8, 2.4)
            : .85;

        final heading = Column(
          children: [
            Semantics(
              header: true,
              child: Text(
                data.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 38 * scale,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (data.slogan.isNotEmpty) ...[
              SizedBox(height: 6 * scale),
              Text(
                data.slogan,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20 * scale, color: AppColors.muted),
              ),
            ],
          ],
        );

        final graphic = ProgressGraphic(
          type: data.chartType,
          raised: raised,
          goal: goal,
        );

        final figures = Column(
          children: [
            Text(
              data.currency.format(raised),
              style: TextStyle(
                fontSize: 54 * scale,
                height: 1.1,
                fontWeight: FontWeight.w800,
                color: AppColors.progress,
              ),
            ),
            Text(
              'raised of ${data.currency.format(goal)} goal',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20 * scale, color: AppColors.muted),
            ),
            if (goal > 0 && raised >= goal) ...[
              SizedBox(height: 10 * scale),
              Text(
                'Goal reached. Thank you!',
                style: TextStyle(
                  fontSize: 24 * scale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
            if (data.communities.length > 1) ...[
              SizedBox(height: 16 * scale),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: selected == null,
                    onSelected: (_) => setState(() => _community = null),
                  ),
                  for (final c in data.communities)
                    ChoiceChip(
                      label: Text(c.name),
                      selected: selected?.name == c.name,
                      onSelected: (_) => setState(() => _community = c.name),
                    ),
                ],
              ),
            ],
          ],
        );

        final donors = _Donors(recent: recent, data: data, scale: scale);

        if (!wide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                const SizedBox(height: 24),
                SizedBox(height: 260, child: graphic),
                const SizedBox(height: 20),
                figures,
                const SizedBox(height: 28),
                donors,
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.all(32 * scale),
          child: Column(
            children: [
              heading,
              SizedBox(height: 24 * scale),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          Expanded(child: graphic),
                          SizedBox(height: 18 * scale),
                          figures,
                        ],
                      ),
                    ),
                    SizedBox(width: 40 * scale),
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(child: donors),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Donors extends StatelessWidget {
  const _Donors({
    required this.recent,
    required this.data,
    required this.scale,
  });
  final List<RecentDonation> recent;
  final ChartData data;
  final double scale;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Recent donations',
        style: TextStyle(fontSize: 22 * scale, fontWeight: FontWeight.w700),
      ),
      Text(
        '${data.donationCount} in total',
        style: TextStyle(fontSize: 15 * scale, color: AppColors.muted),
      ),
      SizedBox(height: 12 * scale),
      if (recent.isEmpty)
        Text(
          'The first donation will appear here.',
          style: TextStyle(fontSize: 17 * scale, color: AppColors.muted),
        ),
      for (final r in recent)
        Container(
          key: ValueKey(r.id),
          padding: EdgeInsets.symmetric(vertical: 11 * scale),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (r.amount != null) ...[
                const SizedBox(width: 12),
                Text(
                  data.currency.format(r.amount!),
                  style: TextStyle(
                    fontSize: 20 * scale,
                    color: AppColors.progress,
                  ),
                ),
              ],
            ],
          ),
        ),
    ],
  );
}
