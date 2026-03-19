import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/auth/app_role.dart';
import '../../../core/auth/session_providers.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key, required this.blocked});
  final bool blocked;

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  AppRole _role = AppRole.customer;
  bool _isSignUp = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final client = ref.watch(supabaseClientProvider);
    final isDemo = client == null;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'E-Commerce',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isDemo
                          ? 'Demo mode (no backend configured).'
                          : 'Sign in to continue.',
                      textAlign: TextAlign.center,
                    ),
                    if (widget.blocked) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Your account is blocked. Please contact support.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _RolePicker(
                      role: _role,
                      onChanged: (r) => setState(() => _role = r),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                    ],
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () => isDemo ? _demoSignIn() : _emailAuth(client),
                      child: Text(_busy
                          ? 'Please wait...'
                          : (_isSignUp ? 'Create account' : 'Sign in')),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _busy ? null : () => setState(() => _isSignUp = !_isSignUp),
                      child: Text(_isSignUp
                          ? 'Already have an account? Sign in'
                          : 'New here? Create an account'),
                    ),
                    const SizedBox(height: 8),
                    if (!isDemo) ...[
                      const Divider(),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : () => _googleAuth(client),
                        icon: const Icon(Icons.login),
                        label: const Text('Continue with Google'),
                      ),
                    ] else ...[
                      const Divider(),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _DemoRoleButton(role: AppRole.customer, onTap: _demoQuick),
                          _DemoRoleButton(role: AppRole.seller, onTap: _demoQuick),
                          _DemoRoleButton(role: AppRole.admin, onTap: _demoQuick),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _demoQuick(AppRole role) async {
    setState(() {
      _role = role;
      _error = null;
    });
    await _demoSignIn();
  }

  Future<void> _demoSignIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(demoAuthControllerProvider.notifier).signInDemo(role: _role);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _emailAuth(SupabaseClient client) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      final password = _password.text;
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email and password are required.');
      }

      if (_isSignUp) {
        final res = await client.auth.signUp(
          email: email,
          password: password,
          data: {'role': _role.name},
        );
        if (res.user != null) {
          await client.auth.updateUser(UserAttributes(data: {'role': _role.name}));
        }
      } else {
        await client.auth.signInWithPassword(email: email, password: password);
        await client.auth.updateUser(UserAttributes(data: {'role': _role.name}));
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _googleAuth(SupabaseClient client) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Works across Android/iOS/Web/Desktop by launching the system browser.
      // Requires configuring Google provider in Supabase.
      await client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: null,
      );
      await client.auth.updateUser(UserAttributes(data: {'role': _role.name}));
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _RolePicker extends StatelessWidget {
  const _RolePicker({required this.role, required this.onChanged});
  final AppRole role;
  final ValueChanged<AppRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<AppRole>(
      value: role,
      onChanged: (v) => v == null ? null : onChanged(v),
      items: AppRole.values
          .map(
            (r) => DropdownMenuItem(value: r, child: Text('Role: ${r.label}')),
          )
          .toList(growable: false),
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
      ),
    );
  }
}

class _DemoRoleButton extends StatelessWidget {
  const _DemoRoleButton({required this.role, required this.onTap});
  final AppRole role;
  final ValueChanged<AppRole> onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => onTap(role),
      child: Text('Demo ${role.label}'),
    );
  }
}

