import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../main.dart';
import 'home_screen.dart';

class EnterNameScreen extends StatefulWidget {
  final String phoneNumber;
  final String firebaseToken;

  const EnterNameScreen({
    super.key,
    required this.phoneNumber,
    required this.firebaseToken,
  });

  @override
  State<EnterNameScreen> createState() => _EnterNameScreenState();
}

class _EnterNameScreenState extends State<EnterNameScreen> {
  final TextEditingController nameController = TextEditingController();

  bool isLoading = false;

  final Color primary = const Color(0xFF4F7CFF);

  void saveName() async {
    if (nameController.text.trim().isEmpty) {
      showMessage("Enter your name");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      var res = await ApiService.login(
        widget.phoneNumber,
        nameController.text.trim(),
        widget.firebaseToken,
      );

      if (res == null) {
        setState(() {
          isLoading = false;
        });

        showMessage("Login failed");
        return;
      }

      if (globalFcmToken != null) {
        await ApiService.saveFcmToken(globalFcmToken!);
      }

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      showMessage("Something went wrong");
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  InputDecoration inputDecoration() {
    return InputDecoration(
      hintText: "Your Name",
      hintStyle: const TextStyle(color: Colors.white38),
      prefixIcon: Icon(Icons.person, color: primary),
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
        borderSide: BorderSide(color: primary, width: 2),
      ),
    );
  }

  Widget buildButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: isLoading ? null : saveName,
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                "Continue",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090B10),
      body: Stack(
        children: [

          Container(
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
          ),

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

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF11151E),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFF242C3B),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primary.withOpacity(.35),
                                blurRadius: 40,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: Icon(
                            Icons.person,
                            size: 90,
                            color: primary,
                          ),
                        ),

                        const SizedBox(height: 25),

                        Text(
                          "Welcome to ParkIt",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 30,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "Looks like this is your first login.\nPlease tell us your name.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 35),

                        TextField(
                          controller: nameController,
                          cursorColor: primary,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                          decoration: inputDecoration(),
                        ),

                        const SizedBox(height: 35),

                        buildButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fade().slideY(begin: .2);
  }
}