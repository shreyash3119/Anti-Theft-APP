import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:antitheft_frontend/pages/login_page.dart';
import 'package:antitheft_frontend/pages/devices_page.dart';

const String SUPABASE_URL = "https://sxelmztxhvqkpnzlupzw.supabase.co";
const String SUPABASE_ANON_KEY =
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InN4ZWxtenR4aHZxa3Buemx1cHp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQyNDAyMTMsImV4cCI6MjA3OTgxNjIxM30.K4DNBPdwsk90JEj4CLp7KM8b-Hs-CVpL5xge-51n_6E";
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(url: SUPABASE_URL, anonKey: SUPABASE_ANON_KEY);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return MaterialApp(
      title: "Anti-Theft IOT Application",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: user == null ? LoginPage() : Devices(),
      debugShowCheckedModeBanner:false
    );
  }
}
