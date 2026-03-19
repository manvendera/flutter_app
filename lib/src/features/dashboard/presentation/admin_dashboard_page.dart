import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_providers.dart';
import '../../catalog/presentation/catalog_providers.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productListProvider);
    final client = ref.watch(supabaseClientProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              if (client == null) {
                await ref.read(demoAuthControllerProvider.notifier).signOut();
              } else {
                await client.auth.signOut();
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final cols = w >= 900 ? 3 : 1;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: const [
                  _StatCard(title: 'Total Sales', value: '₹—', subtitle: 'Wire to transactions'),
                  _StatCard(title: 'Orders', value: '—', subtitle: 'Wire to orders'),
                  _StatCard(title: 'Users', value: '—', subtitle: 'Wire to profiles'),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('User management'),
              subtitle: const Text('Block/unblock users (stub UI).'),
              trailing: FilledButton.tonal(
                onPressed: () => _showStub(context, 'User management'),
                child: const Text('Open'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text('Products', style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      TextButton(
                        onPressed: () => ref.invalidate(productListProvider),
                        child: const Text('Refresh'),
                      ),
                    ],
                  ),
                  products.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $e'),
                    ),
                    data: (items) => Column(
                      children: items
                          .take(6)
                          .map(
                            (p) => ListTile(
                              title: Text(p.title),
                              subtitle: Text('₹${p.price.toStringAsFixed(0)} • ${p.category}'),
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Transactions'),
              subtitle: const Text('Monitor all payments (stub UI).'),
              trailing: FilledButton.tonal(
                onPressed: () => _showStub(context, 'Transactions'),
                child: const Text('Open'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _showStub(BuildContext context, String title) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: const Text(
          'This is a production-ready placeholder. Wire this screen to Supabase/Firebase/Node APIs '
          'via repository + use-case layers.',
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.subtitle});
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

