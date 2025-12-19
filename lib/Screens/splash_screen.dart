import 'package:flutter/material.dart';
import 'home_screen.dart';
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
 Future.delayed(const Duration(seconds: 2), () {
  if (!mounted) return;
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => const HomeScreen(),
    ),
  );
});
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
             begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
               Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],   
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:  [
           Image.asset(
           'assets/image3.png',
            width: 200,
             height: 200,
            ),
              SizedBox(height: 0),
            Text(
              'Weather App',
              style: TextStyle(
                fontSize: 28,
                color: const Color.fromARGB(255, 208, 206, 206),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
