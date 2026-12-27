import 'package:flutter_fundraising_goal_chart/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads amounts in both number conventions', () {
    const cases = {
      '250': 250.0,
      '12.5': 12.5,
      '12,5': 12.5,
      '1,250': 1250.0,
      '1.250': 1250.0,
      '1,250.50': 1250.5,
      '1.250,50': 1250.5,
      '1,250,000': 1250000.0,
      r'$ 1,000': 1000.0,
    };
    cases.forEach((text, value) => expect(parseAmount(text), value));
  });

  test('rejects text that is not a positive amount', () {
    for (final text in ['', 'abc', '-5', '0', '0.001', '1e5', '99999999999']) {
      expect(parseAmount(text), isNull, reason: text);
    }
  });

  test('formats with the campaign currency', () {
    expect(Currency.dollar.format(1250), r'$1,250');
    expect(Currency.turkishLira.format(1250.5), '₺1,250.50');
    expect(Currency.fromLabel('Euro'), Currency.euro);
    expect(Currency.fromLabel(null), Currency.dollar);
  });
}
