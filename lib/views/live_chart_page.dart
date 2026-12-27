import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/core/platform/platform.dart';
import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';
import 'package:flutter_fundraising_goal_chart/models/chart_data.dart';
import 'package:flutter_fundraising_goal_chart/services/campaign_repository.dart';
import 'package:flutter_fundraising_goal_chart/widgets/app_shell.dart';
import 'package:flutter_fundraising_goal_chart/widgets/chart_view.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// What people see through a share link.
class PublicLiveChartPage extends StatefulWidget {
  const PublicLiveChartPage({super.key, required this.id});
  final String id;

  @override
  State<PublicLiveChartPage> createState() => _PublicLiveChartPageState();
}

class _PublicLiveChartPageState extends State<PublicLiveChartPage> {
  late final _chart = context.read<CampaignRepository>().watchPublicChart(
    widget.id,
  );

  @override
  Widget build(BuildContext context) => StreamBuilder<ChartData?>(
    stream: _chart,
    builder: (context, snapshot) => _LiveScaffold(
      loading: snapshot.connectionState == ConnectionState.waiting,
      failed: snapshot.hasError,
      data: snapshot.data,
      missing:
          'This chart is private or no longer exists. '
          'Ask the organizer for a new link.',
    ),
  );
}

/// The same chart for its owner. It works while sharing is off.
class OwnerLiveChartPage extends StatefulWidget {
  const OwnerLiveChartPage({super.key, required this.id});
  final String id;

  @override
  State<OwnerLiveChartPage> createState() => _OwnerLiveChartPageState();
}

class _OwnerLiveChartPageState extends State<OwnerLiveChartPage> {
  late final CampaignRepository _repository = context.read();
  late final _uid = context.read<AuthController>().uid;
  late final _campaign = _repository.watchCampaign(_uid, widget.id);
  late final _donations = _repository.watchDonations(_uid, widget.id);

  @override
  Widget build(BuildContext context) => StreamBuilder<Campaign?>(
    stream: _campaign,
    builder: (context, campaign) => StreamBuilder<List<Donation>>(
      stream: _donations,
      builder: (context, donations) => _LiveScaffold(
        loading:
            campaign.connectionState == ConnectionState.waiting ||
            donations.connectionState == ConnectionState.waiting,
        failed: campaign.hasError || donations.hasError,
        data: campaign.data == null || donations.data == null
            ? null
            : ChartData.fromCampaign(campaign.data!, donations.data!),
        missing: 'This campaign no longer exists.',
        backTo: Routes.campaign(widget.id),
      ),
    ),
  );
}

class _LiveScaffold extends StatelessWidget {
  const _LiveScaffold({
    required this.loading,
    required this.failed,
    required this.data,
    required this.missing,
    this.backTo,
  });

  final bool loading;
  final bool failed;
  final ChartData? data;
  final String missing;
  final String? backTo;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (failed) return const Scaffold(body: loadFailed);
    if (data == null) {
      return MessagePage(
        icon: Icons.lock_outline,
        title: 'Chart not available',
        message: missing,
      );
    }
    return Title(
      title: '${data!.title} · Charity Progress',
      color: AppColors.primary,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned.fill(child: ChartView(data: data!)),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  if (backTo != null)
                    IconButton(
                      tooltip: 'Back to campaign',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => context.go(backTo!),
                    ),
                  const IconButton(
                    tooltip: 'Full screen',
                    icon: Icon(Icons.fullscreen),
                    onPressed: toggleFullscreen,
                  ),
                ],
              ),
            ),
            if (backTo == null)
              Positioned(
                right: 12,
                bottom: 4,
                child: TextButton(
                  onPressed: () => openMarketingSite('/'),
                  child: const Text(
                    'Free live chart by Charity Progress',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
