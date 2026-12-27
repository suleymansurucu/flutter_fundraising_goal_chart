import 'package:flutter_fundraising_goal_chart/core/routes/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

String? go(String url, {bool signedIn = false}) =>
    redirectFor(signedIn: signedIn, uri: Uri.parse(url));

void main() {
  test('private pages ask visitors to sign in and remember the address', () {
    expect(go('/campaigns/1/edit'), '/sign-in?from=%2Fcampaigns%2F1%2Fedit');
    expect(go('/dashboard', signedIn: true), isNull);
  });

  test('shared charts are open to everyone', () {
    expect(go('/c/abc'), isNull);
  });

  test('signing in returns to the remembered page', () {
    expect(go('/sign-in?from=%2Fprofile', signedIn: true), '/profile');
    expect(go('/sign-in', signedIn: true), '/dashboard');
  });

  test('ignores return addresses on other sites', () {
    for (final bad in ['https://evil.test', '//evil.test', r'/\evil.test']) {
      expect(
        go('/sign-in?from=${Uri.encodeQueryComponent(bad)}', signedIn: true),
        '/dashboard',
      );
    }
  });
}
