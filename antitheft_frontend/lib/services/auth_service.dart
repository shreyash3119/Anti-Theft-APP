// lib/services/auth_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class AuthService {
  /// LOGIN (normal)
  static Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      final res = await supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      if (res.session != null) {
        return {"success": true, "message": "Logged in successfully"};
      } else {
        return {"success": false, "message": "Invalid email or password"};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  /// SIGNUP (simplified)
  /// Always treat user creation as success.
  static Future<Map<String, dynamic>> signUp(String email, String password) async {
    try {
      final res = await supabase.auth.signUp(
        email: email.trim(),
        password: password,
      );

      // If a user was created → signup succeeded (even without session)
      if (res.user != null) {
        return {"success": true, "message": "Signup successful"};
      } else {
        return {"success": false, "message": "Signup failed"};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<void> signOut() async {
    await supabase.auth.signOut();
  }
}
