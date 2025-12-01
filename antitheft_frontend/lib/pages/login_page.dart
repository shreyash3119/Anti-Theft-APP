import 'package:flutter/material.dart';
import 'package:antitheft_frontend/services/auth_service.dart';
import 'package:antitheft_frontend/pages/devices_page.dart';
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

    setState(() {
      _loading = false;
    });

    if (!res['success']) {
      setState(() {
        _error = res['message'];
      });
      return;
    }

    if (widget.onSignIn != null) {
      widget.onSignIn!();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => Devices()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('sign In')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailCtrl,
              decoration: InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 8),
            TextField(
              controller: _passwordCtrl,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: TextStyle(color: Colors.red)),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loading ? null : _doSignIn,
              child: _loading
                  ? SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text('Sign In'),
            ),
            SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SignupPage()),
              ),
              child: Text('Don`t have an accout? Sign Up'),
            ),
          ],
        ),
      ),
    );
  }
}
