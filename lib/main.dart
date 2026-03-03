import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/theme_provider.dart'; // ⬅️ نیا تھیم پرووائیڈر امپورٹ کیا ہے
import 'screens/main_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()), // ⬅️ پرووائیڈر رجسٹر کر دیا
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ⬅️ پرووائیڈر سے موجودہ موڈ (لائٹ یا ڈارک) حاصل کر رہے ہیں
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SpendWise',
      themeMode: themeProvider.themeMode, // ⬅️ ایپ کا موڈ پرووائیڈر کے کنٹرول میں دے دیا

      // ☀️ لائٹ تھیم (Light Theme) کی مکمل سیٹنگز
      theme: ThemeData(
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        primaryColor: const Color(0xFF3B4371),
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),

      // 🌙 ڈارک تھیم (Dark Theme) کی مکمل سیٹنگز
      darkTheme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: 'Roboto',
          primaryColor: const Color(0xFF1E1E2C), // ڈارک بلو/بلیک شیڈ
          scaffoldBackgroundColor: const Color(0xFF121212), // پروفیشنل ڈارک بیک گراؤنڈ
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          cardColor: const Color(0xFF1E1E2C), // ڈارک موڈ میں کارڈز کا رنگ
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color(0xFF1E1E2C),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.grey,
          )
      ),
      home: const MainScreen(),
    );
  }
}