import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/screens/account/account_screen.dart';
import 'package:get_slip_mobile_application/screens/activity/points_activity_screen.dart';
import 'package:get_slip_mobile_application/screens/home/home_screen.dart';
import 'package:get_slip_mobile_application/screens/invite/invite_friends_screen.dart';
import 'package:get_slip_mobile_application/screens/onboarding/how_it_works_screen.dart';
import 'package:get_slip_mobile_application/screens/receipts/my_receipts_screen.dart';
import 'package:get_slip_mobile_application/screens/review/review_receipt_screen.dart';
import 'package:get_slip_mobile_application/screens/rewards/rewards_screen.dart';
import 'package:get_slip_mobile_application/screens/scan/scan_receipt_screen.dart';
import 'package:get_slip_mobile_application/screens/shell/main_shell.dart';
import 'package:get_slip_mobile_application/screens/success/receipt_accepted_screen.dart';

GoRouter createRouter(AppProvider appProvider) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/home',
    refreshListenable: appProvider,
    redirect: (context, state) {
      if (!appProvider.initialized) return null;

      final isOnboarding = state.matchedLocation == '/onboarding';
      if (!appProvider.isOnboardingComplete && !isOnboarding) {
        return '/onboarding';
      }
      if (appProvider.isOnboardingComplete && isOnboarding) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            const HowItWorksScreen(fromOnboarding: true),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/receipts',
                builder: (context, state) => const MyReceiptsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/rewards',
                builder: (context, state) => const RewardsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/scan',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ScanReceiptScreen(),
      ),
      GoRoute(
        path: '/review',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return ReviewReceiptScreen(
            imagePath: extra['imagePath'] as String,
            parsed: extra['parsed'] as ParsedReceipt,
          );
        },
      ),
      GoRoute(
        path: '/success',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final receipt = state.extra as Receipt;
          return ReceiptAcceptedScreen(receipt: receipt);
        },
      ),
      GoRoute(
        path: '/activity',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PointsActivityScreen(),
      ),
      GoRoute(
        path: '/invite',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const InviteFriendsScreen(),
      ),
      GoRoute(
        path: '/how-it-works',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const HowItWorksScreen(),
      ),
    ],
  );
}
