import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:parking_app/utils/app_logger.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import '../main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'enter_name_screen.dart';

class OtpLoginScreen extends StatefulWidget {
  const OtpLoginScreen({super.key});

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  String? verificationId;
  bool otpSent = false;
  bool isLoading = false;
  final Color primary = const Color(0xFF4F7CFF);

  // 📲 SEND OTP
  void sendOtp() async {
    if (isLoading) return;
    if (phoneController.text.length != 10) {
      showMessage("Enter valid phone number");
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91${phoneController.text}',

        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
        },

        verificationFailed: (FirebaseAuthException e) {
          setState(() => isLoading = false);
          showMessage(e.message ?? "OTP failed");
        },

        codeSent: (String verId, int? resendToken) {
          setState(() {
            verificationId = verId;
            otpSent = true;
            isLoading = false;
          });
        },

        codeAutoRetrievalTimeout: (String verId) {
          verificationId = verId;
        },
      );
    } catch (e) {
      setState(() => isLoading = false);
      showMessage("Failed to send OTP");
    }
  }

  // 🔐 VERIFY OTP + BACKEND LOGIN
  void verifyOtp() async {
    if (isLoading) return;
    if (otpController.text.length != 6) {
      showMessage("Enter valid OTP");
      return;
    }

    if (verificationId == null) {
      showMessage("Something went wrong. Try again.");
      return;
    }

    // 🔥 ADD THIS

    setState(() => isLoading = true);

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: otpController.text,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      String? firebaseToken = await FirebaseAuth.instance.currentUser!
          .getIdToken();

      if (firebaseToken == null) {
        showMessage("Failed to get Firebase token");
        return;
      }

      var check = await ApiService.userExists(phoneController.text);

      if (check == null) {
        setState(() => isLoading = false);
        showMessage("Something went wrong.");
        return;
      }

      if (check["exists"] == false) {
        if (!mounted) return;

        setState(() => isLoading = false);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => EnterNameScreen(
              phoneNumber: phoneController.text,
              firebaseToken: firebaseToken,
            ),
          ),
        );

        return;
      }

      // 🔥 Backend login
      var res = await ApiService.login(phoneController.text, "", firebaseToken);

      if (res == null) {
        if (!mounted) return;
        setState(() => isLoading = false);
        showMessage("Login failed. Try again.");
        return;
      }

      // 🔥 SAVE FCM TOKEN
      if (globalFcmToken != null) {
        await ApiService.saveFcmToken(globalFcmToken!);

        AppLogger.debug("FCM token saved successfully");
      }

      if (!mounted) return;
      setState(() => isLoading = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage("Invalid OTP or network error");
      AppLogger.debug("VERIFY OTP ERROR: $e");
    }
  }

  // 🔁 RESEND OTP
  void resendOtp() {
    otpController.clear();
    sendOtp();
  }

  // 🔔 SHOW MESSAGE
  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,

      hintStyle: const TextStyle(color: Colors.white38),

      prefixIcon: Icon(icon, color: primary),

      filled: true,

      fillColor: const Color(0xFF0D1118),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF2C3550)),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFF4F7CFF), width: 2),
      ),
    );
  }

  Widget buildButton(String text, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,

        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                text,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090B10),
      body: Stack(
        children: [
          /// BACKGROUND
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [Color(0xFF090B10), Color(0xFF111827)],
              ),
            ),
          ),

          /// GRID EFFECT
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withOpacity(.15),
              ),
            ),
          ),

          /// MAIN CONTENT
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11151E),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFF242C3B)),
                    ),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        /// LOGO
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primary.withOpacity(.35),
                                blurRadius: 40,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.local_parking_rounded,
                            size: 90,
                            color: primary,
                          ),
                        ),

                        SizedBox(height: 20),

                        /// TITLE
                        Text(
                          "Welcome Back",
                          style: GoogleFonts.poppins(
                            color: primary,
                            fontSize: 18,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          "OTP Login",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 10),

                        Text(
                          "Login to continue your parking experience",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),

                        SizedBox(height: 35),

                        /// PHONE FIELD
                        TextField(
                          cursorColor: primary,
                          controller: phoneController,
                          enabled: !otpSent,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: Colors.white),
                          decoration: inputDecoration(
                            "Phone Number",
                            Icons.phone,
                          ),
                        ),

                        SizedBox(height: 20),

                        if (!otpSent) SizedBox(height: 30),

                        /// SEND OTP BUTTON
                        if (!otpSent) buildButton("Send OTP", sendOtp),

                        /// OTP SECTION
                        if (otpSent) ...[
                          SizedBox(height: 25),

                          Pinput(
                            controller: otpController,
                            length: 6,
                            defaultPinTheme: PinTheme(
                              width: 55,
                              height: 60,
                              textStyle: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D1118),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFF2C3550),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 30),

                          buildButton("Verify OTP", verifyOtp),

                          SizedBox(height: 15),

                          TextButton(
                            onPressed: isLoading ? null : resendOtp,
                            child: Text(
                              "Resend OTP",
                              style: TextStyle(color: primary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ).animate().fade().slideY(begin: 0.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
