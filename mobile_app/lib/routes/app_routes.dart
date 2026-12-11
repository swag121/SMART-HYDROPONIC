import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/otp_verification_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/main_screen.dart';
import '../screens/devices/wifi_setup_screen.dart';
import '../screens/devices/device_connect_screen.dart';
import '../screens/devices/device_detail_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';
  static const String mainNavigation = '/main';
  static const String wifiSetup = '/wifi-setup';
  static const String deviceConnect = '/device-connect';
  static const String deviceDetail = '/device-detail';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      otpVerification: (context) => const OtpVerificationScreen(),
      resetPassword: (context) => const ResetPasswordScreen(),
      mainNavigation: (context) => const MainScreen(),
      wifiSetup: (context) => WifiSetupScreen(),
      deviceConnect: (context) => DeviceConnectScreen(),
      deviceDetail: (context) => DeviceDetailScreen(),
    };
  }
}
