import 'package:flutter/material.dart';
import 'login_page.dart';
import 'register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Modern Professional Color Palette
    const primaryNavy = Color(0xFF1E3A8A); // Deep Navy
    const accentBlue = Color(0xFF2563EB); // Bright Royal Blue

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Decorative Background (Abstract Circles)
          Positioned(
            top: -80,
            right: -80,
            child: CircleAvatar(
              radius: 120,
              backgroundColor: primaryNavy.withOpacity(0.05),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: accentBlue.withOpacity(0.03),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // 2. Logo with Soft Shadow
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryNavy.withOpacity(0.15),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Image.asset(
                          'assets/logo.jpg',
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.directions_car_rounded,
                                size: 80,
                                color: primaryNavy,
                              ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // 3. Typography & Branding
                  const Text(
                    "SMART GIG PASSENGER",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      color: primaryNavy,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Your reliable campus companion.\nFast, safe, and convenient.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF64748B), // Slate grey
                      height: 1.4,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // 4. Primary Login Button
                  _buildButton(
                    context,
                    label: "LOGIN",
                    color: primaryNavy,
                    textColor: Colors.white,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 5. Outline Register Button
                  _buildButton(
                    context,
                    label: "CREATE ACCOUNT",
                    color: Colors.transparent,
                    textColor: primaryNavy,
                    isOutlined: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RegisterPage()),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 6. Footer Legal Text
                  const Opacity(
                    opacity: 0.5,
                    child: Text(
                      "By continuing, you agree to our Terms & Privacy",
                      style: TextStyle(fontSize: 12, color: primaryNavy),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to keep code clean
  Widget _buildButton(
    BuildContext context, {
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
    bool isOutlined = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: isOutlined ? 0 : 4,
          shadowColor: color.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: isOutlined
                ? const BorderSide(color: Color(0xFF1E3A8A), width: 2)
                : BorderSide.none,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
