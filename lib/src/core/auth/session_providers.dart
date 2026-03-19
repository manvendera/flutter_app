import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_role.dart';
import 'app_user.dart';

final demoAuthControllerProvider =
    NotifierProvider<DemoAuthController, AsyncValue<AppUser?>>(
  DemoAuthController.new,
);

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  // If Supabase isn't initialized (no dart-define), this returns null.
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
});

final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    // No backend configured; treat as signed out.
    return const Stream.empty();
  }
  return client.auth.onAuthStateChange;
});

/// App user stream (maps Supabase session + profile metadata -> `AppUser`).
///
/// Assumption (Supabase): role is stored in:
/// - `auth.users.user_metadata.role` OR
/// - a `profiles` table (recommended) (wired later; for now we read metadata).
final currentUserProvider = StreamProvider<AppUser?>((ref) async* {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    yield null;
    return;
  }

  yield _mapUser(client.auth.currentUser);
  await for (final state in client.auth.onAuthStateChange) {
    yield _mapUser(state.session?.user);
  }
});

AppUser? _mapUser(User? user) {
  if (user == null) return null;
  final email = user.email ?? '';
  final meta = user.userMetadata ?? const <String, dynamic>{};
  final role = AppRoleX.tryParse(meta['role']?.toString()) ?? AppRole.customer;
  final name = meta['name']?.toString();
  final isBlocked = (meta['blocked'] == true) || (meta['blocked']?.toString() == 'true');
  return AppUser(id: user.id, email: email, role: role, name: name, isBlocked: isBlocked);
}

/// Unified "session user" used by routing and UI.
///
/// If Supabase isn't configured, this falls back to demo auth state.
final sessionUserProvider = Provider<AsyncValue<AppUser?>>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return ref.watch(demoAuthControllerProvider);
  }
  return ref.watch(currentUserProvider);
});

class DemoAuthController extends Notifier<AsyncValue<AppUser?>> {
  @override
  AsyncValue<AppUser?> build() => const AsyncValue.data(null);

  Future<void> signInDemo({
    required AppRole role,
    String email = 'demo@ecom.app',
  }) async {
    state = const AsyncValue.loading();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    state = AsyncValue.data(
      AppUser(
        id: 'demo-${role.name}',
        email: email,
        role: role,
        name: 'Demo ${role.label}',
      ),
    );
  }

  Future<void> signOut() async {
    state = const AsyncValue.data(null);
  }
}

