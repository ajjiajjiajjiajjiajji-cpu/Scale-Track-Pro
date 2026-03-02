import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weighing_machine_manager/core/providers/auth_provider.dart';

import 'package:weighing_machine_manager/ui/auth/login_screen.dart';
import 'package:weighing_machine_manager/ui/core/main_scaffold.dart';
import 'package:weighing_machine_manager/ui/dashboard/dashboard_screen.dart';
import 'package:weighing_machine_manager/ui/customers/customers_screen.dart';
import 'package:weighing_machine_manager/ui/sales/sales_screen.dart';
import 'package:weighing_machine_manager/ui/stampings/stampings_screen.dart';
import 'package:weighing_machine_manager/ui/admin/admin_screen.dart';
import 'package:weighing_machine_manager/ui/admin/users_screen.dart';

part 'app_router.g.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authStateChangesProvider);
  final userData = ref.watch(currentUserDataProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      if (authState.isLoading || userData.isLoading) return null;

      final isAuth = authState.value != null;
      final isLoggingIn = state.uri.path == '/login';

      if (!isAuth) {
        return isLoggingIn ? null : '/login';
      }

      // If user is authenticated but not yet resolved in Firestore, wait.
      if (userData.value == null && !userData.isLoading && !userData.hasError) {
        return null;
      }

      if (userData.value != null && !userData.value!.active) {
        ref.read(authNotifierProvider).signOut();
        return '/login';
      }

      if (isLoggingIn && isAuth && userData.value != null) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/customers',
            builder: (context, state) => const CustomersScreen(),
          ),
           GoRoute(
            path: '/sales',
            builder: (context, state) => const SalesScreen(),
          ),
           GoRoute(
            path: '/stampings',
            builder: (context, state) => const StampingsScreen(),
          ),
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminScreen(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UsersScreen(),
          ),
        ],
      ),
    ],
  );
}
