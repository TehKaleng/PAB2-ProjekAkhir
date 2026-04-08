import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riview_game/utils/crypto_helper.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorText = '';
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signUp() async {
    final prefs = await SharedPreferences.getInstance();

    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final bio = _bioController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || username.isEmpty || password.isEmpty) {
      setState(() => _errorText = 'Semua field wajib diisi (name, username, password)');
      return;
    }

    if (password.length < 8 ||
        !password.contains(RegExp(r'[A-Z]')) ||
        !password.contains(RegExp(r'[a-z]')) ||
        !password.contains(RegExp(r'[0-9]'))) {
      setState(() {
        _errorText = 'Password minimal 8 karakter, huruf besar, kecil, dan angka';
      });
      return;
    }

    final encryptedName = CryptoHelper.encrypt(name);
    final encryptedUsername = CryptoHelper.encrypt(username);
    final encryptedPassword = CryptoHelper.encrypt(password);
    
    if (email.isNotEmpty) {
      final encryptedEmail = CryptoHelper.encrypt(email);
      await prefs.setString('email', encryptedEmail);
    }
    if (bio.isNotEmpty) {
      final encryptedBio = CryptoHelper.encrypt(bio);
      await prefs.setString('bio', encryptedBio);
    }

    await prefs.setString('name', encryptedName);
    await prefs.setString('username', encryptedUsername);
    await prefs.setString('password', encryptedPassword);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sign Up berhasil'))
    );

    Navigator.pushReplacementNamed(context, '/signin');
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
                    'Create Account',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Register to get started',
                    style: TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 40),

                  // NAME
                  _buildInputField(
                    controller: _nameController,
                    hint: 'Full name',
                    icon: Icons.person,
                  ),

                  const SizedBox(height: 16),

                  // EMAIL
                  _buildInputField(
                    controller: _emailController,
                    hint: 'Email (optional)',
                    icon: Icons.email,
                  ),

                  const SizedBox(height: 16),

                  // BIO
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 242, 211),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _bioController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Bio (optional)',
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.info_outline),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // USERNAME
                  _buildInputField(
                    controller: _usernameController,
                    hint: 'Username',
                    icon: Icons.account_circle,
                  ),

                  const SizedBox(height: 16),

                  // PASSWORD
                  _buildInputField(
                    controller: _passwordController,
                    hint: 'Password',
                    icon: Icons.lock,
                    obscureText: _obscurePassword,
                    errorText: _errorText.isEmpty ? null : _errorText,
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
                  ),

                  const SizedBox(height: 30),

                  // SIGN UP BUTTON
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
                        onPressed: _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Daftar',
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // INPUT FIELD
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
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        errorText: errorText,
        filled: true,
        fillColor: const Color.fromARGB(255, 255, 242, 211),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
} // <-- ADDED MISSING BRACE HERE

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