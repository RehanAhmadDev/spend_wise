import 'package:local_auth/local_auth.dart';
// ⬅️ یہ والی لائن ایرر ختم کرے گی، اسے لازمی ڈالیں

import 'package:flutter/services.dart';

class AuthService {
  static final LocalAuthentication _auth = LocalAuthentication();

  // 1. کیا ڈیوائس پر بائیو میٹرک موجود ہے؟
  static Future<bool> hasBiometrics() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canCheck = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canCheck;
    } on PlatformException catch (e) {
      print("Biometric Check Error: $e");
      return false;
    }
  }

  // 2. فنگر پرنٹ سے تصدیق
  static Future<bool> authenticate() async {
    final isAvailable = await hasBiometrics();
    if (!isAvailable) return true;

    try {
      return await _auth.authenticate(
        localizedReason: 'Please authenticate to open SpendWise',
      );
    } catch (e) {
      return true;
    }
  }
}