// lib/pages/signup_page.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'devices_page.dart'; // <- your main app page

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  Future<void> _doSignUp() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    if (email.isEmpty || pass.isEmpty || confirm.isEmpty) {
      setState(() => _error = "All fields are required");
      return;
    }

    if (pass != confirm) {
      setState(() => _error = "Passwords do not match");
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await AuthService.signUp(email, pass);

    setState(() => _loading = false);

    if (res['success']) {
      // ⭐ DIRECTLY GO INSIDE APP ⭐
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DevicesPage()),
      );
    } else {
      setState(() => _error = res['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Sign Up")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailCtrl,
              decoration: InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _passCtrl,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            TextField(
              controller: _confirmCtrl,
              decoration: InputDecoration(labelText: "Confirm Password"),
              obscureText: true,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(_error!, style: TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _doSignUp,
              child: _loading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Create Account"),
            ),
          ],
        ),
      ),
    );
  }
}
