import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riview_game/utils/crypto_helper.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String _errorText = '';
  bool _obscurePassword = true;

  void _signIn() async {
    final prefs = await SharedPreferences.getInstance();

    final inputUsername = _usernameController.text.trim();
    final inputPassword = _passwordController.text.trim();

    final encryptedUsername = prefs.getString('username');
    final encryptedPassword = prefs.getString('password');

    if (encryptedUsername == null || encryptedPassword == null) {
      setState(() => _errorText = 'User belum terdaftar');
      return;
    }

    final savedUsername = CryptoHelper.decrypt(encryptedUsername);
    final savedPassword = CryptoHelper.decrypt(encryptedPassword);

    if (inputUsername == savedUsername && inputPassword == savedPassword) {
      await prefs.setBool('isSignedIn', true);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      setState(() => _errorText = 'Username atau password salah');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND GRADIENT
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color.fromARGB(255, 255, 244, 218)],
                stops: [0.0, 0.85],
              ),
            ),
          ),
          // CURVE BACKGROUND
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(
                height: 260,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.fromARGB(255, 252, 209, 110),
                      Color.fromARGB(255, 141, 221, 255),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // CONTENT
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 120),

                  // LOGO
                  Image.asset(
                    'assets/images/logo.png',
                    width: 500,
                  ),
                  const SizedBox(height: 20),

                  // TITLE
                  const Text(
                    'Welcome Back',
                    style: TextStyle(fontSize: 33, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Login to your account',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 40),

                  // USERNAME
                  _buildInputField(
                    controller: _usernameController,
                    hint: 'Full name',
                    icon: Icons.person,
                  ),

                  const SizedBox(height: 16),

                  // PASSWORD
                  _buildInputField(
                    controller: _passwordController,
                    hint: 'Password',
                    icon: Icons.lock,
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    errorText: _errorText.isEmpty ? null : _errorText,
                  ),

                  const SizedBox(height: 10),

                  const SizedBox(height: 30),

                  // LOGIN BUTTON
                  SizedBox(
                    width: 220,
                    height: 48,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Color.fromARGB(255, 158, 226, 255),
                            Color.fromARGB(255, 255, 233, 183),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: ElevatedButton(
                        onPressed: _signIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SIGN UP LINK
                  RichText(
                    text: TextSpan(
                      text: 'Belum punya akun? ',
                      style: const TextStyle(color: Colors.black),
                      children: [
                        TextSpan(
                          text: 'Daftar',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushNamed(context, '/signup');
                            },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // INPUT FIELD WIDGET
  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.black),
        suffixIcon: suffixIcon,
        errorText: errorText,
        filled: true,
        fillColor: const Color.fromARGB(255, 253, 240, 210),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// WAVE CLIPPER
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 60);

    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 60,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
