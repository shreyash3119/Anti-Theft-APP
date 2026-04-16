import 'package:flutter/material.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:antitheft_frontend/pages/login_page.dart';
import 'package:antitheft_frontend/pages/devices_page.dart';

const String SUPABASE_URL = "https://tntlhzgmfhkmnoyclvch.supabase.co/";
const String SUPABASE_ANON_KEY =
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRudGxoemdtZmhrbW5veWNsdmNoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzYzMjQ3MjEsImV4cCI6MjA5MTkwMDcyMX0.2oH2qbfPJ-JXvkEH66zcljFxvkWazy3pr_XU69ZMMvw";


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase once
  await Supabase.initialize(
    url: SUPABASE_URL,
    anonKey: SUPABASE_ANON_KEY,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Anti-Theft IOT Application",
      theme: ThemeData(primarySwatch: Colors.blue),
      // Register routes centrally so pushNamed works reliably
      routes: {
        '/': (ctx) => const AuthGate(), // root decides what to show
        '/login': (ctx) => const LoginPage(),
        '/devices': (ctx) => const DevicesPage(),
        // add other named routes here if needed
      },
      initialRoute: '/',
      debugShowCheckedModeBanner: false,
    );
  }
}

/// AuthGate: chooses login or devices page based on session and listens
/// for auth state changes so UI updates automatically.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _supabase = Supabase.instance.client;
  StreamSubscription? _authSub;

  @override
  void initState() {
    super.initState();
    // Listen for auth state changes and rebuild when they happen.
    // onAuthStateChange returns a Stream of AuthChangeEvent + Session pair
    // (API shape depends on supabase_flutter version). We don't need the payload,
    // just rebuild to pick the correct page.
    try {
      _authSub = _supabase.auth.onAuthStateChange.listen((_) {
        if (mounted) setState(() {});
      });
    } catch (e) {
      // If the SDK shape differs, fallback: no subscription (still works),
      // because we read currentUser when building.
      debugPrint('Auth subscription not available: $e');
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _authSub = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _supabase.auth.currentUser;
    // If there's no user, show login. If signed in, show devices.
    // These are real Widgets (no Navigator push) so no route-generator errors.
    if (user == null) {
      return const LoginPage();
    } else {
      return const DevicesPage();
    }
  }
}
