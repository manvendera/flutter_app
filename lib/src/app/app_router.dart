import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/app_role.dart';
import '../core/auth/session_providers.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/dashboard/presentation/admin_dashboard_page.dart';
import '../features/dashboard/presentation/customer_shell.dart';
import '../features/dashboard/presentation/seller_dashboard_page.dart';
import '../features/catalog/presentation/product_details_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionUserProvider);

  return GoRouter(
    initialLocation: '/sign-in',
    refreshListenable: _GoRouterRefresh(ref),
    redirect: (context, state) {
      final isSigningIn = state.matchedLocation == '/sign-in';

      return session.when(
        loading: () => null,
        error: (_, __) => isSigningIn ? null : '/sign-in',
        data: (user) {
          if (user == null) {
            return isSigningIn ? null : '/sign-in';
          }
          if (user.isBlocked) return '/sign-in?blocked=true';

          final target = switch (user.role) {
            AppRole.admin => '/admin',
            AppRole.seller => '/seller',
            AppRole.customer => '/c',
          };

          if (isSigningIn) return target;

          // prevent cross-role access
          if (state.matchedLocation.startsWith('/admin') && user.role != AppRole.admin) {
            return target;
          }
          if (state.matchedLocation.startsWith('/seller') && user.role != AppRole.seller) {
            return target;
          }
          if (state.matchedLocation.startsWith('/c') && user.role != AppRole.customer) {
            return target;
          }
          return null;
        },
      );
    },
    routes: [
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => SignInPage(
          blocked: state.uri.queryParameters['blocked'] == 'true',
        ),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: '/seller',
        builder: (context, state) => const SellerDashboardPage(),
      ),
      GoRoute(
        path: '/c',
        builder: (context, state) => const CustomerShell(),
        routes: [
          GoRoute(
            path: 'p/:id',
            builder: (context, state) => ProductDetailsPage(
              productId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),
    ],
  );
});

class _GoRouterRefresh extends ChangeNotifier {
  _GoRouterRefresh(this.ref) {
    _sub = ref.listen<AsyncValue<dynamic>>(sessionUserProvider, (_, __) {
      notifyListeners();
    });
  }

  final Ref ref;
  late final ProviderSubscription<AsyncValue<dynamic>> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

