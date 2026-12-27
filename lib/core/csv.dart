import 'package:flutter_fundraising_goal_chart/models/campaign.dart';

/// The leading BOM makes Excel read the file as UTF-8.
String donationsToCsv(List<Donation> donations) {
  final rows = [
    ['Date', 'Donor', 'Community', 'Amount'],
    for (final d in donations)
      [
        d.at.toIso8601String(),
        _safe(d.donorName),
        _safe(d.community),
        d.amount.toStringAsFixed(2),
      ],
  ];
  return '\uFEFF${rows.map((r) => r.map(_quote).join(',')).join('\r\n')}\r\n';
}

String _quote(String value) => '"${value.replaceAll('"', '""')}"';

/// Stops spreadsheets from running a name such as `=HYPERLINK(...)`.
String _safe(String value) =>
    RegExp(r'^[=+\-@\t\r]').hasMatch(value) ? "'$value" : value;
