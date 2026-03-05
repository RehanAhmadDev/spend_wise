import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ⬅️ ایپ بند کرنے کے لیے ضروری ہے
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_screen.dart';
import 'services/auth_service.dart'; // ⬅️ ابھی جو سروس بنائی اسے امپورٹ کیا

void main() async {
  // ⬅️ فلٹر کے انجن کو بتانا کہ ہم کچھ 'async' کام کرنے والے ہیں
  WidgetsFlutterBinding.ensureInitialized();

  // ⬅️ ایپ کھلنے سے پہلے بائیو میٹرک تصدیق مانگیں
  bool authenticated = await AuthService.authenticate();

  if (authenticated) {
    // اگر یوزر کامیاب ہو گیا تو ایپ چلے گی
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TransactionProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const MyApp(),
      ),
    );
  } else {
    // اگر یوزر فیل ہو گیا یا کینسل کر دیا تو ایپ مکمل بند ہو جائے گی
    SystemNavigator.pop();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SpendWise',
      themeMode: themeProvider.themeMode,

      // لائٹ تھیم (Light Theme)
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

      // ڈارک تھیم (Dark Theme)
      darkTheme: ThemeData(
          brightness: Brightness.dark,
          fontFamily: 'Roboto',
          primaryColor: const Color(0xFF1E1E2C),
          scaffoldBackgroundColor: const Color(0xFF121212),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          cardColor: const Color(0xFF1E1E2C),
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