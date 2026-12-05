// Authors: Christos Georgakopoulos, Britney Ferguson
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:cecs453_lab08/auth/auth_repository.dart';
import 'package:cecs453_lab08/widgets/auth_widgets.dart';

/// Reads all data entirely from Auth Repository state.
/// Stored locally in auth
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      bottomNavigationBar: const AuthStatusBar(),
      body: user == null
          ? const Center(child: Text('Not signed in'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                ),

                // Reads out information about the user, replacing with 'N/A' if they can't be found
                _Info(Icons.email, 'Email', user.email ?? 'N/A'),
                _Info(Icons.badge, 'Display name', user.displayName ?? 'N/A'),
                _Info(Icons.login, 'Signed in with', auth.providerLabel),
                _Info(
                  Icons.mark_email_read,
                  'Email verified',
                  user.emailVerified ? 'Yes' : 'No',
                ),
                _Info(
                  Icons.schedule,
                  'Last sign-in',
                  user.metadata.lastSignInTime?.toLocal().toString() ?? 'N/A',
                ),
                _Info(Icons.fingerprint, 'User ID', user.uid),
                const SizedBox(height: 24),

                // Logout button
                FilledButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          try {
                            await auth.signOut();
                          } catch (e) {
                            if (context.mounted) showAuthError(context, e);
                          }
                        },
                ),
              ],
            ),
    );
  }
}

// Class to store information about the user as a card for display
class _Info extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Info(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: SelectableText(value),
      ),
    );
  }
}
