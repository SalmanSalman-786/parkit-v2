import 'package:flutter/material.dart';
import 'package:guard_app/screens/guard_main_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  // 🔐 LOGIN FUNCTION (FINAL VERSION)
  void login() async {
    FocusScope.of(context).unfocus(); // 🔥 close keyboard

    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      showMsg("Enter username & password");
      return;
    }

    setState(() => isLoading = true);

    try {
      final res = await ApiService.guardLogin(username, password);

      if (!mounted) return; // 🔥 prevent crash
      setState(() => isLoading = false);

      // 🔥 ROLE CHECK
      if (res['role'] != "GUARD") {
        showMsg("Access denied ❌ Not a guard");
        return;
      }

      // 🔥 TOKEN CHECK (extra safety)
      if (res["accessToken"] == null || res["refreshToken"] == null) {
        showMsg("Login failed");
        return;
      }

      // ✅ SUCCESS
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString("parkingId", res["assignedParkingId"] ?? "");

      await prefs.setString("parkingName", res["assignedParkingName"] ?? "");

      await prefs.setString("guardName", res["name"] ?? "");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => GuardMainScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);

      String msg = e.toString();

      if (msg.contains("SESSION_EXPIRED")) {
        showMsg("Session expired. Login again 🔐");
      } else if (msg.contains("401") || msg.contains("Invalid")) {
        showMsg("Invalid credentials ❌");
      } else {
        showMsg("Server error ⚠️ Try again");
      }
    }
  }

  void showMsg(String msg) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 45, bottom: 40),

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3F51F5), Color(0xFF00BCD4)],
                  ),

                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),

                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),

                      decoration: BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.security,
                        size: 70,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Guard Portal",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Secure access to ParkIt",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),

                child: Container(
                  padding: const EdgeInsets.all(24),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Column(
                    children: [
                      buildTextField(),

                      const SizedBox(height: 18),

                      buildPasswordField(),

                      const SizedBox(height: 28),

                      buildLoginButton(),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 35),

              Text(
                "Powered by ParkIt",
                style: TextStyle(color: Colors.grey.shade600),
              ),

              const SizedBox(height: 6),

              Text(
                "Smart Parking Management",
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField() {
    return TextField(
      controller: usernameController,
      textInputAction: TextInputAction.next,

      decoration: InputDecoration(
        labelText: "Username",

        prefixIcon: const Icon(Icons.person, color: Color(0xFF3F51F5)),

        filled: true,
        fillColor: Colors.grey.shade100,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),

          borderSide: const BorderSide(color: Color(0xFF3F51F5), width: 2),
        ),
      ),
    );
  }

  Widget buildPasswordField() {
    return TextField(
      controller: passwordController,
      obscureText: true,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => login(),

      decoration: InputDecoration(
        labelText: "Password",

        prefixIcon: const Icon(Icons.lock, color: Color(0xFF3F51F5)),

        filled: true,
        fillColor: Colors.grey.shade100,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),

          borderSide: const BorderSide(color: Color(0xFF3F51F5), width: 2),
        ),
      ),
    );
  }

  Widget buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,

      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3F51F5), Color(0xFF00BCD4)],
          ),

          borderRadius: BorderRadius.circular(18),
        ),

        child: ElevatedButton(
          onPressed: isLoading ? null : login,

          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),

          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "LOGIN",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(width: 8),

                    Icon(Icons.arrow_forward_rounded, color: Colors.white),
                  ],
                ),
        ),
      ),
    );
  }
}
