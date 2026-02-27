import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  Future<void> login() async {
    setState(() => _loading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      /// STEP 1: LOGIN AUTH
      final auth = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (auth.user == null) throw Exception("Login failed");

      /// STEP 2: GET PASSENGER RECORD
      final passenger = await Supabase.instance.client
          .from('passengers')
          .select()
          .eq('gmail', email)
          .maybeSingle();

      if (passenger == null) {
        throw Exception("Passenger record not found");
      }

      /// STEP 3: SAVE PASSENGER ID
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('passenger_id', passenger['id']);

      /// STEP 4: GO PROFILE
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ProfilePage(passengerData: passenger),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Passenger Login",
                  style: TextStyle(fontSize: 24)),

              const SizedBox(height: 30),

              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email"),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: _loading ? null : login,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text("LOGIN"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
