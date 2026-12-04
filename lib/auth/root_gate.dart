// Authors: Christos Georgakopoulos, Britney Ferguson
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/home_page.dart';
import '../screens/login_page.dart';
import 'auth_repository.dart';

/// Chooses the first screen from the global auth state: no user shows the
/// login screen, a signed-in user shows the home screen.
///
/// When the signed-in user changes (sign-in, sign-out or switching accounts)
/// it also closes any screens pushed on top (Register, Forgot Password,
/// Account...), so the change is visible no matter where it happened.
class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  String? _lastUid;

  @override
  void initState() {
    super.initState();
    _lastUid = context.read<AuthRepository>().user?.uid;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthRepository>().user;

    if (user?.uid != _lastUid) {
      _lastUid = user?.uid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      });
    }

    return user == null ? const LoginPage() : const HomePage();
  }
}
