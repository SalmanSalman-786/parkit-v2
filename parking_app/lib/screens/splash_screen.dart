import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parking_app/main.dart';
import 'package:parking_app/screens/home_screen.dart';
import 'package:parking_app/screens/otp_login_screen.dart';
import 'package:parking_app/services/api_service.dart';
import 'package:parking_app/services/secure_storage_service.dart';
import 'package:parking_app/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> _ensureMinimumSplashTime(DateTime start) async {
    final elapsed = DateTime.now().difference(start);

    if (elapsed < const Duration(seconds: 1)) {
      await Future.delayed(
        const Duration(seconds: 1) - elapsed,
      );
    }
  }

  Future<void> clearSession() async {
    await SecureStorageService.clearTokens();

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("userId");
    await prefs.remove("role");
    await prefs.remove("name");
    await prefs.remove("phone");
  }

  Future<void> checkLogin() async {
    final start = DateTime.now();

    final prefs = await SharedPreferences.getInstance();

    String? refreshToken =
        await SecureStorageService.getRefreshToken();

    // No refresh token
    if (refreshToken == null || refreshToken.isEmpty) {
      await clearSession();

      await _ensureMinimumSplashTime(start);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const OtpLoginScreen(),
        ),
      );
      return;
    }

    // Refresh access token
    bool refreshed = await ApiService.refreshAccessToken();

    if (!refreshed) {
      await clearSession();

      await _ensureMinimumSplashTime(start);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const OtpLoginScreen(),
        ),
      );
      return;
    }

    // Save FCM token
    try {
      globalFcmToken ??=
          await FirebaseMessaging.instance.getToken();

      if (globalFcmToken != null) {
        await ApiService.saveFcmToken(globalFcmToken!);
      }
    } catch (e) {
      AppLogger.debug("FCM save failed: $e");
    }

    await _ensureMinimumSplashTime(start);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
    );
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
              Color(0xFF090B10),
              Color(0xFF111827),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 140,
                  width: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C6FF).withOpacity(.35),
                        blurRadius: 60,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_parking_rounded,
                    color: Color(0xFF00C6FF),
                    size: 90,
                  ),
                ),

                const SizedBox(height: 35),

                Text(
                  "ParkIt",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Smart Parking System",
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Fast • Secure • Smart",
                  style: GoogleFonts.poppins(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 60),

                const SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Color(0xFF00C6FF),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  "Loading...",
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}