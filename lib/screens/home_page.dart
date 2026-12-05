// Authors: Christos Georgakopoulos, Britney Ferguson
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_repository.dart';
import '../widgets/auth_widgets.dart';
import 'account_page.dart';
import 'login_page.dart';

/// Home page for our authorized user

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
    final user = auth.user;
    final theme = Theme.of(context);
    final name = user?.displayName;
    final photo = user?.photoURL;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          // Simple logout button on same plane as title
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: auth.isLoading ? null : () => _signOut(context),
          ),
        ],
      ),

      // Status bar on the bottom of the screen to display login status at all times
      bottomNavigationBar: const AuthStatusBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(

                  // The user's profile picture
                  child: CircleAvatar(
                    radius: 44,
                    backgroundImage: photo != null ? NetworkImage(photo) : null,
                    child: photo == null
                        ? const Icon(Icons.person, size: 44)
                        : null,
                  ),
                ),
                const SizedBox(height: 16),

                // Display the user's display name
                // Returns just "Welcome!" if the user doesn't have a display name (I.e., Non-Google login)
                Text(
                  name == null || name.isEmpty ? 'Welcome!' : 'Welcome, $name!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),

                // Displays the user's Email
                Text(
                  'You are logged in as ${user?.email ?? 'unknown'}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.account_circle),
                  label: const Text('View Account'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AccountPage()),
                  ),
                ),
                const SizedBox(height: 12),

                // Button to switch account (Doesn't actually log the user out)
                OutlinedButton.icon(
                  icon: const Icon(Icons.switch_account),
                  label: const Text('Switch Account'),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  ),
                ),
                const SizedBox(height: 12),

                // Button that terminates the user's session, Logs them out
                TextButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                  onPressed: auth.isLoading ? null : () => _signOut(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Small helper method that logs out the user
  Future<void> _signOut(BuildContext context) async {
    try {
      await context.read<AuthRepository>().signOut();
    } catch (e) {
      if (context.mounted) showAuthError(context, e);
    }
  }
}
