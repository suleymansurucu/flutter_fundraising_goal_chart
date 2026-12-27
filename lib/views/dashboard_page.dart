import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';
import 'package:flutter_fundraising_goal_chart/services/campaign_repository.dart';
import 'package:flutter_fundraising_goal_chart/widgets/app_shell.dart';
import 'package:flutter_fundraising_goal_chart/widgets/progress_graphic.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final _campaigns = context.read<CampaignRepository>().watchCampaigns(
    context.read<AuthController>().uid,
  );

  @override
  Widget build(BuildContext context) {
    final create = FilledButton.icon(
      onPressed: () => context.go(Routes.newCampaign),
      icon: const Icon(Icons.add),
      label: const Text('New campaign'),
    );
    return AppShell(
      title: 'My campaigns',
      actions: [create],
      child: StreamBuilder<List<Campaign>>(
        stream: _campaigns,
        builder: (context, snapshot) {
          if (snapshot.hasError) return loadFailed;
          final campaigns = snapshot.data;
          if (campaigns == null) {
            return const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (campaigns.isEmpty) {
            return const Panel(
              child: Message(
                icon: Icons.flag_outlined,
                title: 'Create your first campaign',
                message:
                    'Set a goal, record donations as they come in and '
                    'show the progress on any screen.',
              ),
            );
          }
          return LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 900
                  ? 3
                  : box.maxWidth >= 600
                  ? 2
                  : 1;
              final width = (box.maxWidth - 16 * (columns - 1)) / columns;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final c in campaigns)
                    SizedBox(
                      width: width,
                      child: _CampaignCard(key: ValueKey(c.id), campaign: c),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _CampaignCard extends StatefulWidget {
  const _CampaignCard({super.key, required this.campaign});
  final Campaign campaign;

  @override
  State<_CampaignCard> createState() => _CampaignCardState();
}

class _CampaignCardState extends State<_CampaignCard> {
  late final _totals = context.read<CampaignRepository>().totals(
    widget.campaign.ownerId,
    widget.campaign.id,
  );

  @override
  Widget build(BuildContext context) {
    final c = widget.campaign;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(Routes.campaign(c.id)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FutureBuilder(
            future: _totals,
            builder: (context, snapshot) {
              final raised = snapshot.data?.raised ?? 0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.name.isEmpty ? 'Untitled' : c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Tooltip(
                        message: c.isPublic
                            ? 'Anyone with the link can view'
                            : 'Only you can view',
                        child: Icon(
                          c.isPublic ? Icons.public : Icons.lock_outline,
                          size: 18,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    snapshot.hasData
                        ? c.currency.format(raised)
                        : snapshot.hasError
                        ? 'Total unavailable'
                        : '…',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.progress,
                    ),
                  ),
                  Text(
                    'of ${c.currency.format(c.goal)}',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: c.goal > 0 ? (raised / c.goal).clamp(0, 1) : 0,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.progress,
                    backgroundColor: AppColors.track,
                    semanticsLabel: 'Progress',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    snapshot.hasData
                        ? '${percentLabel(raised, c.goal)} · '
                              '${snapshot.data!.count} donations'
                        : ' ',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
