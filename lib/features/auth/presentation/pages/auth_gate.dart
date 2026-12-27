import 'package:flutter/material.dart';

import '../../data/auth_local_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = const AuthLocalService();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _authenticated = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated) {
      return widget.child;
    }

    final hasPassword = _auth.hasPassword;
    return Scaffold(
      appBar: AppBar(
        title: Text(hasPassword ? 'App Lock' : 'Set App Password'),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: hasPassword ? 'Password' : 'New password',
                  ),
                  onSubmitted: (_) => hasPassword
                      ? _login()
                      : _setup(),
                ),
                if (!hasPassword) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _confirmController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                    ),
                    onSubmitted: (_) => _setup(),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: hasPassword ? _login : _setup,
                    child: Text(hasPassword ? 'Unlock' : 'Save password'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setup() async {
    if (_passwordController.text.isEmpty ||
        _passwordController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords must match')),
      );
      return;
    }
    if (await _auth.setupPassword(_passwordController.text)) {
      if (!mounted) {
        return;
      }
      _passwordController.clear();
      _confirmController.clear();
      setState(() => _authenticated = true);
    }
  }

  void _login() {
    final authenticated = _auth.verifyPassword(_passwordController.text);
    _passwordController.clear();
    if (authenticated) {
      setState(() => _authenticated = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect password')),
      );
    }
  }
}
