import 'package:flutter/material.dart';
import 'package:flutter_fundraising_goal_chart/controllers/auth_controller.dart';
import 'package:flutter_fundraising_goal_chart/views/auth_pages.dart';
import 'package:flutter_fundraising_goal_chart/views/campaign_editor_page.dart';
import 'package:flutter_fundraising_goal_chart/views/campaign_page.dart';
import 'package:flutter_fundraising_goal_chart/views/dashboard_page.dart';
import 'package:flutter_fundraising_goal_chart/views/live_chart_page.dart';
import 'package:flutter_fundraising_goal_chart/views/profile_page.dart';
import 'package:flutter_fundraising_goal_chart/widgets/app_shell.dart';
import 'package:go_router/go_router.dart';

abstract final class Routes {
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const dashboard = '/dashboard';
  static const newCampaign = '/campaigns/new';
  static const profile = '/profile';
  static String campaign(String id) => '/campaigns/$id';
  static String editCampaign(String id) => '/campaigns/$id/edit';
  static String liveCampaign(String id) => '/campaigns/$id/live';
  static String publicChart(String id) => '/c/$id';

  /// Sign-in links remember where the visitor was heading.
  static String withFrom(String path, String? from) =>
      from == null ? path : '$path?from=${Uri.encodeQueryComponent(from)}';
}

/// Only paths inside this app are accepted as a return address.
String? safeReturnPath(String? from) =>
    from != null && RegExp(r'^/[A-Za-z0-9]').hasMatch(from) ? from : null;

/// Decides whether a visitor has to be sent elsewhere.
String? redirectFor({required bool signedIn, required Uri uri}) {
  final path = uri.path;
  final from = safeReturnPath(uri.queryParameters['from']);
  if (path == '/') return Routes.dashboard;
  const authPages = {Routes.signIn, Routes.signUp, Routes.forgotPassword};
  if (authPages.contains(path)) {
    return signedIn ? from ?? Routes.dashboard : null;
  }
  final isPrivate =
      path == Routes.dashboard ||
      path == Routes.profile ||
      path.startsWith('/campaigns');
  return isPrivate && !signedIn ? Routes.withFrom(Routes.signIn, path) : null;
}

GoRouter buildRouter(AuthController auth) => GoRouter(
  refreshListenable: auth,
  redirect: (context, state) =>
      redirectFor(signedIn: auth.isSignedIn, uri: state.uri),
  errorBuilder: (context, state) => const MessagePage(
    icon: Icons.explore_off_outlined,
    title: 'Page not found',
    message: 'The address may be mistyped, or the page has moved.',
  ),
  routes: [
    GoRoute(path: '/', redirect: (_, __) => Routes.dashboard),
    GoRoute(
      path: Routes.signIn,
      builder: (_, state) =>
          SignInPage(from: state.uri.queryParameters['from']),
    ),
    GoRoute(
      path: Routes.signUp,
      builder: (_, state) =>
          SignUpPage(from: state.uri.queryParameters['from']),
    ),
    GoRoute(
      path: Routes.forgotPassword,
      builder: (_, __) => const ForgotPasswordPage(),
    ),
    GoRoute(path: Routes.dashboard, builder: (_, __) => const DashboardPage()),
    GoRoute(path: Routes.profile, builder: (_, __) => const ProfilePage()),
    GoRoute(
      path: Routes.newCampaign,
      builder: (_, __) => const CampaignEditorPage(),
    ),
    GoRoute(
      path: '/campaigns/:id',
      builder: (_, state) =>
          CampaignPage(key: state.pageKey, id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/campaigns/:id/edit',
      builder: (_, state) => CampaignEditorPage(id: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/campaigns/:id/live',
      builder: (_, state) =>
          OwnerLiveChartPage(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/c/:id',
      builder: (_, state) =>
          PublicLiveChartPage(id: state.pathParameters['id']!),
    ),
  ],
);
