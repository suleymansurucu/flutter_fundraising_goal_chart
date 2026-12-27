import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/core/csv.dart';
import 'package:flutter_fundraising_goal_chart/core/money.dart';
import 'package:flutter_fundraising_goal_chart/core/platform/platform.dart';
import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';
import 'package:flutter_fundraising_goal_chart/models/chart_data.dart';
import 'package:flutter_fundraising_goal_chart/services/campaign_repository.dart';
import 'package:flutter_fundraising_goal_chart/widgets/app_shell.dart';
import 'package:flutter_fundraising_goal_chart/widgets/progress_graphic.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Where an organizer runs a campaign: add donations, correct them, share.
class CampaignPage extends StatefulWidget {
  const CampaignPage({super.key, required this.id});
  final String id;

  @override
  State<CampaignPage> createState() => _CampaignPageState();
}

class _CampaignPageState extends State<CampaignPage> {
  late final CampaignRepository _repository = context.read();
  late final _uid = context.read<AuthController>().uid;
  late final _campaign = _repository.watchCampaign(_uid, widget.id);
  late final _donations = _repository.watchDonations(_uid, widget.id);
  bool _deleting = false;

  Future<void> _delete(Campaign campaign, int count) async {
    final sure = await confirm(
      context,
      title: 'Delete "${campaign.name}"?',
      message:
          'This permanently deletes the campaign and its $count donation '
          'records. It cannot be undone. Export the donations first if you '
          'need them.',
      action: 'Delete campaign',
    );
    if (!sure || !mounted) return;
    setState(() => _deleting = true);
    final done = await attempt(
      context,
      () => _repository.deleteCampaign(_uid, campaign.id),
    );
    if (!mounted) return;
    done ? context.go(Routes.dashboard) : setState(() => _deleting = false);
  }

  Future<void> _export(Campaign campaign, List<Donation> donations) async {
    final slug = campaign.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final result = await saveTextFile(
      '${slug.isEmpty ? 'campaign' : slug}-donations.csv',
      donationsToCsv(donations),
    );
    if (mounted) showNotice(context, result);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Campaign?>(
    stream: _campaign,
    builder: (context, campaignSnapshot) => StreamBuilder<List<Donation>>(
      stream: _donations,
      builder: (context, donationSnapshot) {
        final campaign = campaignSnapshot.data;
        final donations = donationSnapshot.data;
        if (campaignSnapshot.hasError || donationSnapshot.hasError) {
          return const AppShell(
            title: 'Campaign',
            backTo: Routes.dashboard,
            child: loadFailed,
          );
        }
        if (_deleting ||
            campaignSnapshot.connectionState == ConnectionState.waiting ||
            donations == null) {
          return AppShell(
            title: _deleting ? 'Deleting…' : 'Loading…',
            child: const Center(child: CircularProgressIndicator()),
          );
        }
        if (campaign == null) {
          return const AppShell(
            title: 'Campaign not found',
            backTo: Routes.dashboard,
            child: Message(
              icon: Icons.search_off,
              title: 'Nothing here',
              message: 'This campaign may have been deleted.',
            ),
          );
        }
        return _build(campaign, donations);
      },
    ),
  );

  Widget _build(Campaign campaign, List<Donation> donations) {
    final data = ChartData.fromCampaign(campaign, donations);
    final entry = Panel(
      title: 'Add a donation',
      child: _DonationForm(campaign: campaign),
    );
    final list = Panel(
      title: 'Donations (${donations.length})',
      child: _DonationList(campaign: campaign, donations: donations),
    );
    final summary = Panel(
      child: Column(
        children: [
          SizedBox(
            height: 190,
            child: ProgressGraphic(
              type: campaign.chartType,
              raised: data.raised,
              goal: data.goal,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            campaign.currency.format(data.raised),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.progress,
            ),
          ),
          Text(
            'of ${campaign.currency.format(data.goal)}',
            style: const TextStyle(color: AppColors.muted),
          ),
          if (data.communities.length > 1) ...[
            const Divider(height: 32),
            for (final c in data.communities)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                    ),
                    Text(
                      '${campaign.currency.format(c.raised)} · '
                      '${percentLabel(c.raised, c.goal)}',
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
    final share = Panel(
      title: 'Share',
      child: _Sharing(campaign: campaign),
    );

    return AppShell(
      title: campaign.name.isEmpty ? 'Untitled' : campaign.name,
      backTo: Routes.dashboard,
      actions: [
        FilledButton.icon(
          onPressed: () => context.go(Routes.liveCampaign(campaign.id)),
          icon: const Icon(Icons.tv),
          label: const Text('Present'),
        ),
        OutlinedButton.icon(
          onPressed: () => context.go(Routes.editCampaign(campaign.id)),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit'),
        ),
        OutlinedButton.icon(
          onPressed: donations.isEmpty
              ? null
              : () => _export(campaign, donations),
          icon: const Icon(Icons.download_outlined),
          label: const Text('Export CSV'),
        ),
        IconButton(
          tooltip: 'Delete campaign',
          onPressed: () => _delete(campaign, donations.length),
          icon: const Icon(Icons.delete_outline, color: AppColors.danger),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = SizedBox(height: 16, width: 16);
          if (box.maxWidth < 820) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [entry, gap, summary, gap, share, gap, list],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [entry, gap, list],
                ),
              ),
              gap,
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [summary, gap, share],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DonationForm extends StatefulWidget {
  const _DonationForm({required this.campaign});
  final Campaign campaign;

  @override
  State<_DonationForm> createState() => _DonationFormState();
}

class _DonationFormState extends State<_DonationForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _nameFocus = FocusNode();
  String? _community;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final campaign = widget.campaign;
    final amount = parseAmount(_amount.text)!;
    final name = _name.text.trim();
    setState(() => _saving = true);
    final saved = await attempt(
      context,
      () => context.read<CampaignRepository>().addDonation(
        campaign,
        community: _selected,
        donorName: name,
        amount: amount,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    // Ready for the next donor straight away.
    _form.currentState!.reset();
    _name.clear();
    _amount.clear();
    _nameFocus.requestFocus();
    showNotice(
      context,
      'Added ${campaign.currency.format(amount)} from '
      '${name.isEmpty ? 'Anonymous' : name}',
    );
  }

  String get _selected {
    final names = widget.campaign.communities.map((c) => c.name);
    return names.contains(_community) ? _community! : names.firstOrNull ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final communities = widget.campaign.communities
        .map((c) => c.name)
        .toSet()
        .toList();
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (communities.length > 1) ...[
            DropdownButtonFormField<String>(
              key: ValueKey(communities.join('|')),
              initialValue: _selected,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Community'),
              items: [
                for (final name in communities)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (value) => _community = value,
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            controller: _name,
            focusNode: _nameFocus,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            inputFormatters: [LengthLimitingTextInputFormatter(100)],
            decoration: const InputDecoration(
              labelText: 'Donor name',
              helperText: 'Leave empty for an anonymous donation',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${widget.campaign.currency.symbol} ',
            ),
            validator: (value) => parseAmount(value ?? '') == null
                ? 'Enter an amount, for example 250'
                : null,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? 'Saving…' : 'Add donation'),
          ),
        ],
      ),
    );
  }
}

class _DonationList extends StatefulWidget {
  const _DonationList({required this.campaign, required this.donations});
  final Campaign campaign;
  final List<Donation> donations;

  @override
  State<_DonationList> createState() => _DonationListState();
}

class _DonationListState extends State<_DonationList> {
  static const _page = 25;
  int _visible = _page;
  String _query = '';

  Future<void> _delete(Donation d) async {
    final donor = d.donorName.isEmpty ? 'Anonymous' : d.donorName;
    final sure = await confirm(
      context,
      title: 'Delete this donation?',
      message:
          '${widget.campaign.currency.format(d.amount)} from $donor will '
          'be removed from the total.',
      action: 'Delete',
    );
    if (!sure || !mounted) return;
    await attempt(
      context,
      () =>
          context.read<CampaignRepository>().deleteDonation(widget.campaign, d),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.donations.isEmpty) {
      return const Text(
        'No donations yet.',
        style: TextStyle(color: AppColors.muted),
      );
    }
    final query = _query.trim().toLowerCase();
    final matches = widget.donations
        .where((d) => d.donorName.toLowerCase().contains(query))
        .toList();
    final date = DateFormat('d MMM y, HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          onChanged: (value) => setState(() {
            _query = value;
            _visible = _page;
          }),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Search donors',
          ),
        ),
        const SizedBox(height: 8),
        if (matches.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No donor matches that search.'),
          ),
        for (final d in matches.take(_visible))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(d.donorName.isEmpty ? 'Anonymous' : d.donorName),
            subtitle: Text(
              [
                if (widget.campaign.communities.length > 1) d.community,
                date.format(d.at),
              ].join(' · '),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.campaign.currency.format(d.amount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete donation',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(d),
                ),
              ],
            ),
          ),
        if (matches.length > _visible)
          TextButton(
            onPressed: () => setState(() => _visible += _page),
            child: Text('Show more (${matches.length - _visible} left)'),
          ),
      ],
    );
  }
}

class _Sharing extends StatefulWidget {
  const _Sharing({required this.campaign});
  final Campaign campaign;

  @override
  State<_Sharing> createState() => _SharingState();
}

class _SharingState extends State<_Sharing> {
  bool _busy = false;

  Future<void> _toggle(bool value) async {
    setState(() => _busy = true);
    await attempt(
      context,
      () =>
          context.read<CampaignRepository>().setPublic(widget.campaign, value),
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final campaign = widget.campaign;
    final link = Uri.base.resolve(Routes.publicChart(campaign.id)).toString();
    final visible = [
      campaign.showDonorNames ? 'full donor names' : 'masked names (A*** Y***)',
      if (campaign.showDonorAmounts) 'individual amounts',
    ].join(' and ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Anyone with the link can view'),
          subtitle: Text('Viewers see the totals, $visible.'),
          value: campaign.isPublic,
          onChanged: _busy ? null : _toggle,
        ),
        if (campaign.isPublic) ...[
          const SizedBox(height: 8),
          SelectableText(link, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link));
              if (context.mounted) showNotice(context, 'Link copied');
            },
            icon: const Icon(Icons.link),
            label: const Text('Copy link'),
          ),
        ],
      ],
    );
  }
}
