import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'pages/profile_page.dart';
import 'pages/welcome_page.dart';
import 'pages/booking_map_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vbuptyttwvomexfjkizm.supabase.co',
    anonKey:
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZidXB0eXR0d3ZvbWV4ZmpraXptIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcxNDE2NjcsImV4cCI6MjA4MjcxNzY2N30.Qx0WSDPen9Qlmtk8FK48H_GHXPig_-YmGKlSiuNJRLg', // Use your full key
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartGig Passenger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme:
        ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A8A)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Map<String, dynamic>? passengerData;

  @override
  void initState() {
    super.initState();
    _checkSession();
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      _checkSession();
    });
  }

  Future<void> _checkSession() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;

    if (user != null) {
      // Check if passenger exists
      final passenger = await client
          .from('passengers')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      // Auto-create passenger if missing
      if (passenger == null) {
        final inserted = await client.from('passengers').insert({
          'user_id': user.id,
          'email': user.email,
          'name': user.email?.split('@')[0] ?? 'Passenger',
        }).select().maybeSingle();

        passengerData = inserted;
      } else {
        passengerData = passenger;
      }

      if (!mounted) return;
      setState(() {});
    } else {
      // No user logged in
      if (!mounted) return;
      setState(() {
        passengerData = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (passengerData == null) {
      return const WelcomePage();
    } else {
      return ProfilePage(passengerData: passengerData!);
    }
  }
}
