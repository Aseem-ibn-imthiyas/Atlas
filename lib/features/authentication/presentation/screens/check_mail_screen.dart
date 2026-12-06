
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CheckMailScreen extends StatelessWidget {
  const CheckMailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFAFFFC),
              Color(0xFFE4FCF3),
              Color(0xFFF9FFFC),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(35, 215, 35, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Atlas Logo
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFF092C35),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.public_rounded,
                        color: Color(0xFF54D9CF),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'ATLAS',
                      style: TextStyle(
                        color: Color(0xFF092C35),
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Heading
                const Text(
                  'Forgot Password',
                  style: TextStyle(
                    color: Color(0xFF092C35),
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                // Description
                const Text(
                  'Check Your Mail For Reset Password Link',
                  style: TextStyle(
                    color: Color(0xFF53615F),
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 48),

                // Message Box Illustration
                Center(
                  child: Image.asset(
                    'assets/images/MessageBox.png',
                    width: 110,
                    height: 110,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 36),

                // Back to Login Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      context.go('/sign-in');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00796B),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Back to Login',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Sign In Navigation
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text(
                        'Remember Your Password? ',
                        style: TextStyle(
                          color: Color(0xFF53615F),
                          fontSize: 14,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          context.go('/sign-in');
                        },
                        child: const Text(
                          'Sign In',
                          style: TextStyle(
                            color: Color(0xFF00796B),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
