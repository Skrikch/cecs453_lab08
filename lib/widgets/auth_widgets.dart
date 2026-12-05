// Authors: Christos Georgakopoulos, Britney Ferguson
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_repository.dart';

/// A collection of helper methods (widgets) that the other

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Enter your password';
  if (value.length < 6) return 'Password must be at least 6 characters';
  return null;
}

/// Shows [error] in a SnackBar, using the friendly message of an [AuthFailure].
void showAuthError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(error.toString()),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
}

/// "Sign in with Google" button. Disabled while any auth request is running.
class GoogleSignInButton extends StatelessWidget {
  final String label;
  const GoogleSignInButton({super.key, this.label = 'Sign in with Google'});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    return OutlinedButton.icon(
      icon: const Text(
        'G',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF4285F4),
        ),
      ),
      label: Text(label),
      onPressed: auth.isLoading
          ? null
          : () async {
              try {
                await auth.signInWithGoogle();
              } catch (e) {
                if (context.mounted) showAuthError(context, e);
              }
            },
    );
  }
}

/// A bar showing the app-wide sign-in state, with a Sign out link when a user
/// is signed in. It takes no arguments: every screen that shows it reads the
/// same global [AuthRepository], which is how the global login is shown.
class AuthStatusBar extends StatelessWidget {
  const AuthStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    final user = auth.user;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: user == null
          ? scheme.surfaceContainerHighest
          : scheme.primaryContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(
                user == null ? Icons.lock_outline : Icons.verified_user,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  user == null
                      ? 'Not signed in'
                      : 'Signed in as ${user.email ?? user.uid} '
                            '(${auth.providerLabel})',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (user != null)
                TextButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          try {
                            await auth.signOut();
                          } catch (e) {
                            if (context.mounted) showAuthError(context, e);
                          }
                        },
                  child: const Text('Sign out'),
                )
              else
                const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
