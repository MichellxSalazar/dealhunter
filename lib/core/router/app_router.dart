import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:dealhunter/core/router/scaffold_with_nav_bar.dart';
import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';
import 'package:dealhunter/features/auth/presentation/sign_in_page.dart';
import 'package:dealhunter/features/auth/presentation/sign_up_page.dart';
import 'package:dealhunter/features/auth/presentation/splash_page.dart';
import 'package:dealhunter/features/categories/presentation/categories_page.dart';
import 'package:dealhunter/features/deals/presentation/deal_detail_page.dart';
import 'package:dealhunter/features/deals/presentation/deals_page.dart';
import 'package:dealhunter/features/deals/presentation/new_deal_page.dart';
import 'package:dealhunter/features/deals/presentation/profile_page.dart';
import 'package:dealhunter/features/stores/presentation/stores_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter buildRouter(AuthViewModel auth) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuthRoute = location == '/sign-in' || location == '/sign-up';
      final isWriteRoute =
          location == '/deals/new' || location.endsWith('/edit');

      switch (auth.status) {
        case AuthStatus.unknown:
          return location == '/splash' ? null : '/splash';
        case AuthStatus.unauthenticated:
          return isAuthRoute ? null : '/sign-in';
        case AuthStatus.authenticated:
          if (isAuthRoute || location == '/splash') return '/deals';
          // Solo los cazadores publican y editan ofertas.
          if (isWriteRoute && !(auth.user?.isHunter ?? false)) return '/deals';
          return null;
      }
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInPage()),
      GoRoute(path: '/sign-up', builder: (_, _) => const SignUpPage()),
      ShellRoute(
        builder: (context, state, child) => ScaffoldWithNavBar(child: child),
        routes: [
          GoRoute(
            path: '/deals',
            builder: (_, _) => const DealsPage(),
            routes: [
              // IMPORTANTE: 'new' va ANTES que ':dealId'; si no, "new" se
              // interpretaria como un id.
              GoRoute(
                path: 'new',
                parentNavigatorKey: rootNavigatorKey,
                builder: (_, _) => const NewDealPage(),
              ),
              GoRoute(
                path: ':dealId',
                parentNavigatorKey: rootNavigatorKey,
                builder: (_, state) =>
                    DealDetailPage(dealId: state.pathParameters['dealId']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, state) =>
                        NewDealPage(dealId: state.pathParameters['dealId']),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(path: '/stores', builder: (_, _) => const StoresPage()),
          GoRoute(
            path: '/categories',
            builder: (_, _) => const CategoriesPage(),
          ),
          GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
        ],
      ),
    ],
  );
}
