import 'package:flutter/material.dart';
import 'dart:async';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // ⬅️ ایک پروفیشنل اینیمیشن کنٹرولر (Fade اور Scale کے لیے)
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2), // 2 سیکنڈ کی اینیمیشن
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutBack, // یہ ایک زبردست پاپ اپ ایفیکٹ دے گا
    );

    _animationController.forward();

    // ⬅️ 3.5 سیکنڈ کے بعد خودکار طریقے سے ہوم سکرین پر لے جائے گا
    Timer(const Duration(milliseconds: 3500), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ایپ کا مین تھیم کلر
      backgroundColor: const Color(0xFF3B4371),
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ⬅️ ایپ کا خوبصورت آئیکن
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ]
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 30),

              // ⬅️ ایپ کا نام
              const Text(
                "SpendWise",
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),

              // ⬅️ ایک پروفیشنل ٹیگ لائن
              Text(
                "Smart Way to Manage Money",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}