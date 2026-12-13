import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/otp_verification_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/auth/password_success_screen.dart';
import '../screens/auth/register_success_screen.dart';
import '../screens/main_screen.dart';
import '../screens/splash/session_gate.dart';
import '../services/auth_service.dart';
import '../screens/devices/wifi_setup_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/devices/device_detail_screen.dart';
import '../screens/sensors/sensor_detail_screen.dart';
import '../screens/sensors/sensor_settings_screen.dart';
import '../screens/settings/profile_screen.dart';
import '../screens/notifications/notification_detail_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';
  static const String mainNavigation = '/main';
  static const String wifiSetup = '/wifi-setup';
  static const String deviceConnect = '/device-connect';
  static const String deviceDetail = '/device-detail';
  static const String sensorDetail = '/sensor-detail';
  static const String sensorSettings = '/sensor-settings';
  static const String profile = '/profile';
  static const String notificationDetail = '/notification-detail';
  static const String passwordSuccess = '/password-success';
  static const String registerSuccess = '/register-success';

  static Map<String, WidgetBuilder> getRoutes({AuthService? authService}) {
    return {
      splash: (context) => SessionGate(authService: authService),
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      forgotPassword: (context) => const ForgotPasswordScreen(),
      otpVerification: (context) => const OtpVerificationScreen(),
      resetPassword: (context) => const ResetPasswordScreen(),
      mainNavigation: (context) => MainScreen(authService: authService),
      wifiSetup: (context) => WifiSetupScreen(),
      deviceConnect: (context) => const OnboardingScreen(),
      deviceDetail: (context) => const DeviceDetailScreen(),
      sensorDetail: (context) => const SensorDetailScreen(),
      sensorSettings: (context) => const SensorSettingsScreen(),
      profile: (context) => const ProfileScreen(),
      notificationDetail: (context) => const NotificationDetailScreen(),
      passwordSuccess: (context) => const PasswordSuccessScreen(),
      registerSuccess: (context) => const RegisterSuccessScreen(),
    };
  }
}