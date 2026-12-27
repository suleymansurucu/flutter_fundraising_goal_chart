import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/core/money.dart';
import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_fundraising_goal_chart/core/theme.dart';
import 'package:flutter_fundraising_goal_chart/models/campaign.dart';
import 'package:flutter_fundraising_goal_chart/services/campaign_repository.dart';
import 'package:flutter_fundraising_goal_chart/widgets/app_shell.dart';
import 'package:flutter_fundraising_goal_chart/widgets/progress_graphic.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// Creates a campaign, or edits one when [id] is given.
class CampaignEditorPage extends StatefulWidget {
  const CampaignEditorPage({super.key, this.id});
  final String? id;

  @override
  State<CampaignEditorPage> createState() => _CampaignEditorPageState();
}

class _CommunityRow {
  _CommunityRow({this.original, String goal = ''})
    : name = TextEditingController(text: original),
      goal = TextEditingController(text: goal);

  /// The saved name, so donations can follow a rename.
  final String? original;
  final TextEditingController name;
  final TextEditingController goal;

  void dispose() {
    name.dispose();
    goal.dispose();
  }
}

class _CampaignEditorPageState extends State<CampaignEditorPage> {
  static const _maxCommunities = 20;

  late final CampaignRepository _repository = context.read();
  late final _uid = context.read<AuthController>().uid;
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _slogan = TextEditingController();
  final _rows = <_CommunityRow>[];
  Currency _currency = Currency.dollar;
  ChartType _chart = ChartType.thermometer;
  bool _showNames = false;
  bool _showAmounts = true;
  bool _isPublic = false;
  bool _loading = false;
  bool _missing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.id == null) {
      _rows.add(_CommunityRow());
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    _loading = true;
    Campaign? campaign;
    try {
      campaign = await _repository.watchCampaign(_uid, widget.id!).first;
    } catch (e) {
      debugPrint('$e');
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (campaign == null) {
        _missing = true;
        return;
      }
      _name.text = campaign.name;
      _slogan.text = campaign.slogan;
      _currency = campaign.currency;
      _chart = campaign.chartType;
      _showNames = campaign.showDonorNames;
      _showAmounts = campaign.showDonorAmounts;
      _isPublic = campaign.isPublic;
      _rows.addAll([
        for (final c in campaign.communities)
          _CommunityRow(
            original: c.name,
            goal: c.goal > 0
                ? c.goal.toStringAsFixed(
                    c.goal == c.goal.roundToDouble() ? 0 : 2,
                  )
                : '',
          ),
      ]);
      if (_rows.isEmpty) _rows.add(_CommunityRow());
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _slogan.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  /// A campaign with a single goal does not need a separate community name.
  String _communityName(_CommunityRow row) =>
      _rows.length == 1 && row.original == null
      ? _name.text.trim()
      : row.name.text.trim();

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final campaign = Campaign(
      id: widget.id ?? _repository.newId(_uid),
      ownerId: _uid,
      name: _name.text.trim(),
      slogan: _slogan.text.trim(),
      currency: _currency,
      showDonorNames: _showNames,
      showDonorAmounts: _showAmounts,
      chartType: _chart,
      communities: [
        for (final row in _rows)
          Community(
            name: _communityName(row),
            goal: parseAmount(row.goal.text)!,
          ),
      ],
      isPublic: _isPublic,
    );
    final renames = {
      for (final row in _rows)
        if (row.original != null && row.original != _communityName(row))
          row.original!: _communityName(row),
    };
    final saved = await attempt(
      context,
      () => widget.id == null
          ? _repository.create(campaign)
          : _repository.update(campaign, renames),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) context.go(Routes.campaign(campaign.id));
  }

  @override
  Widget build(BuildContext context) {
    final back = widget.id == null
        ? Routes.dashboard
        : Routes.campaign(widget.id!);
    final title = widget.id == null ? 'New campaign' : 'Edit campaign';
    if (_loading || _missing) {
      return AppShell(
        title: title,
        backTo: Routes.dashboard,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : loadFailed,
      );
    }
    final single = _rows.length == 1 && _rows.first.original == null;
    const gap = SizedBox(height: 16);

    return AppShell(
      title: title,
      backTo: back,
      maxWidth: 720,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              title: 'About',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    inputFormatters: [LengthLimitingTextInputFormatter(100)],
                    decoration: const InputDecoration(
                      labelText: 'Campaign name',
                    ),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'Give your campaign a name'
                        : null,
                  ),
                  gap,
                  TextFormField(
                    controller: _slogan,
                    inputFormatters: [LengthLimitingTextInputFormatter(200)],
                    decoration: const InputDecoration(
                      labelText: 'Slogan (optional)',
                      helperText: 'Shown under the title on the chart',
                    ),
                  ),
                  gap,
                  DropdownButtonFormField<Currency>(
                    initialValue: _currency,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Currency'),
                    items: [
                      for (final c in Currency.values)
                        DropdownMenuItem(
                          value: c,
                          child: Text('${c.label} (${c.symbol})'),
                        ),
                    ],
                    onChanged: (value) => setState(() => _currency = value!),
                  ),
                ],
              ),
            ),
            gap,
            Panel(
              title: single ? 'Goal' : 'Communities and goals',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, row) in _rows.indexed) ...[
                    _communityFields(index, row, single),
                    gap,
                  ],
                  if (_rows.length < _maxCommunities)
                    OutlinedButton.icon(
                      onPressed: () => setState(() {
                        // The first goal needs its own name from now on.
                        if (single && _rows.first.name.text.isEmpty) {
                          _rows.first.name.text = _name.text.trim();
                        }
                        _rows.add(_CommunityRow());
                      }),
                      icon: const Icon(Icons.add),
                      label: const Text('Add another community or team'),
                    ),
                ],
              ),
            ),
            gap,
            Panel(
              title: 'Chart',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<ChartType>(
                    showSelectedIcon: false,
                    segments: [
                      for (final type in ChartType.values)
                        ButtonSegment(value: type, label: Text(type.title)),
                    ],
                    selected: {_chart},
                    onSelectionChanged: (v) => setState(() => _chart = v.first),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 180,
                    child: ProgressGraphic(type: _chart, raised: 64, goal: 100),
                  ),
                  const Center(
                    child: Text(
                      'Preview with sample numbers',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                  gap,
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show full donor names'),
                    subtitle: const Text(
                      'When off, viewers see "A*** Y***". Ask donors '
                      'before showing their names.',
                    ),
                    value: _showNames,
                    onChanged: (v) => setState(() => _showNames = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show each donation amount'),
                    value: _showAmounts,
                    onChanged: (v) => setState(() => _showAmounts = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _saving
                    ? 'Saving…'
                    : widget.id == null
                    ? 'Create campaign'
                    : 'Save changes',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _communityFields(int index, _CommunityRow row, bool single) {
    final goal = TextFormField(
      controller: row.goal,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'Goal amount',
        prefixText: '${_currency.symbol} ',
      ),
      validator: (v) => parseAmount(v ?? '') == null
          ? 'Enter a goal, for example 10000'
          : null,
    );
    if (single) return goal;
    return Row(
      key: ObjectKey(row),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            controller: row.name,
            inputFormatters: [LengthLimitingTextInputFormatter(100)],
            decoration: InputDecoration(labelText: 'Name ${index + 1}'),
            validator: (value) {
              final name = (value ?? '').trim();
              if (name.isEmpty) return 'Enter a name';
              final same = _rows.where((r) => r.name.text.trim() == name);
              return same.length > 1 ? 'Names must differ' : null;
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: goal),
        if (_rows.length > 1)
          IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.close),
            onPressed: () => setState(() {
              _rows.remove(row);
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => row.dispose(),
              );
            }),
          ),
      ],
    );
  }
}
