import 'package:flutter/material.dart';
import 'package:antitheft_frontend/services/auth_service.dart';
import 'package:antitheft_frontend/pages/signUp_page.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback? onSignIn;
  const LoginPage({this.onSignIn, super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _doSignIn() async {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _error = "Please enter email and password";
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await AuthService.signIn(email, password);

    if (!mounted) return;
    setState(() {
      _loading = false;
    });

    if (res['success'] != true) {
      setState(() {
        _error = res['message']?.toString() ?? 'Login failed';
      });
      return;
    }

    // Success: do NOT navigate here. AuthGate (root) will pick up the auth change
    // and show DevicesPage. Optionally notify the caller (for tests or embedding).
    if (widget.onSignIn != null) {
      widget.onSignIn!();
    }

    // Small UX feedback: show a confirmation. Avoid navigating.
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login successful')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordCtrl,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _doSignIn,
              child: _loading
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Sign In'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignupPage()),
              ),
              child: const Text("Don't have an account? Sign Up"),
            ),
          ],
        ),
      ),
    );
  }
}
