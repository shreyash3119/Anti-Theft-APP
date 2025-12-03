// lib/services/auth_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  static Future<Map<String, dynamic>> signUp(String email, String password) async {
    try {
      final res = await supabase.auth.signUp(
        email: email.trim(),
        password: password,
      );

      if (res.user != null) {
        return {"success": true, "message": "Signup successful"};
      } else {
        return {"success": false, "message": "Signup failed"};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  /// SIGN OUT
  /// Attempts to sign out, verifies the session is cleared, and optionally clears local caches.
  /// Throws an Exception on failure to make the caller handle UI and logging.
  static Future<void> signOut() async {
    try {
      // Attempt supabase sign out
      await supabase.auth.signOut();

      // Optionally clear any app-level persisted data (uncomment if used)
      try {
        final prefs = await SharedPreferences.getInstance();
        // Remove only app keys you store, or use prefs.clear() cautiously.
        // await prefs.clear();
        // Example: prefs.remove('some_key');
      } catch (_) {
        // ignore SharedPreferences errors — not fatal
      }

      // Defensive verification: supabase currentUser should be null
      final user = supabase.auth.currentUser;
      if (user != null) {
        // If still present, try one more time and then raise
        await supabase.auth.signOut();
        final stillUser = supabase.auth.currentUser;
        if (stillUser != null) {
          throw Exception('Sign out did not clear session.');
        }
      }
    } catch (e) {
      // rethrow so caller can show a SnackBar and log the error
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }
}
