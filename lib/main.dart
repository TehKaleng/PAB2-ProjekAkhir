import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/main_screen.dart';
import 'screens/signIn_screen.dart';
import 'screens/signUp_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FilmReviewApp());
}

class FilmReviewApp extends StatelessWidget {
  const FilmReviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Film Review',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Color.fromARGB(255, 103, 209, 255),),
      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/signin': (_) => const SignInScreen(),
        '/signup': (_) => const SignUpScreen(),
        '/main': (_) => const MainScreen(),
      },
    );
  }
}

