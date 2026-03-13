import 'package:flutter/material.dart';
import 'screens/login.dart';
import 'screens/dashboard.dart';
import 'service/authservice.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaundryLink',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Ginamit natin ang primary purple mula sa logo mo
        primaryColor: const Color(0xFF6236FF),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6236FF)),
        useMaterial3: true,
      ),
      home: const Splash(),
    );
  }
}

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  void checkLogin() async {
    // Nagdagdag tayo ng 2 seconds delay para makita ang branding sa Splash screen
    await Future.delayed(const Duration(seconds: 2));

    bool logged = await AuthService.isLoggedIn();

    // ERROR FIX: Siguraduhin na "mounted" pa ang widget bago mag-navigate
    if (!mounted) return;

    if (logged) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Dashboard()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Login()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Para malinis ang white background
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // LAUNDRYLINK Branding para sa Splash Screen
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  "LAUNDRY",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF6236FF),
                  ),
                ),
                Text(
                  "LINK",
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1DB954),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            // Ginawa nating purple ang indicator para terno sa brand
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6236FF)),
            ),
          ],
        ),
      ),
    );
  }
}