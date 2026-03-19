import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/theme_mode_controller.dart';
import '../../../core/auth/app_role.dart';
import '../../../core/auth/session_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(sessionUserProvider);
    final client = ref.watch(supabaseClientProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (user) {
          if (user == null) return const Center(child: Text('Not signed in.'));
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(user.name ?? user.email),
                  subtitle: Text('${user.email} • ${user.role.label}'),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: themeMode == ThemeMode.dark,
                      onChanged: (v) => ref
                          .read(themeModeControllerProvider.notifier)
                          .setMode(v ? ThemeMode.dark : ThemeMode.light),
                      title: const Text('Dark mode'),
                    ),
                    ListTile(
                      title: const Text('Theme'),
                      subtitle: Text('Current: ${themeMode.name}'),
                      trailing: PopupMenuButton<ThemeMode>(
                        onSelected: (m) => ref.read(themeModeControllerProvider.notifier).setMode(m),
                        itemBuilder: (_) => ThemeMode.values
                            .map((m) => PopupMenuItem(value: m, child: Text(m.name)))
                            .toList(growable: false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () async {
                  if (client == null) {
                    await ref.read(demoAuthControllerProvider.notifier).signOut();
                  } else {
                    await client.auth.signOut();
                  }
                },
                child: const Text('Sign out'),
              ),
            ],
          );
        },
      ),
    );
  }
}

