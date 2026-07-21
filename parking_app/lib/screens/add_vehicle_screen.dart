import 'package:flutter/material.dart';
import 'package:parking_app/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final numberController = TextEditingController();

  String type = "FOUR_WHEELER";
  bool isLoading = false;

  bool isValidVehicleNumber(String number) {
    final regex = RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{1,3}[0-9]{1,4}$');

    return regex.hasMatch(number);
  }

  @override
  void initState() {
    super.initState();

    numberController.addListener(() {
      setState(() {});
    });
  }

  // 🔔 MESSAGE
  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // 🚗 ADD VEHICLE
  void addVehicle() async {
    String number = numberController.text.trim().toUpperCase();

    if (number.isEmpty) {
      showMessage("Enter vehicle number");
      return;
    }

    if (!isValidVehicleNumber(number)) {
      showMessage("Enter a valid vehicle number");
      return;
    }

    if (number.length < 5) {
      showMessage("Invalid vehicle number");
      return;
    }

    try {
      setState(() => isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString("userId");

      if (userId == null) {
        showMessage("User not found");
        return;
      }

      var data = {"vehicleNumber": number, "type": type};

      String res = await ApiService.addVehicle(userId, data);

      if (!mounted) return;

      showMessage(res);

      Navigator.pop(context);
    } catch (e) {
      AppLogger.debug("Add vehicle failed: $e");
      showMessage("Failed to add vehicle");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090B10),

      body: SafeArea(
        child: Stack(
          children: [
            // Blue Glow
            Positioned(
              top: -180,
              right: -120,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4F7CFF).withOpacity(.18),
                ),
              ),
            ),

            SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF151922),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),

                      const Spacer(),

                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF151922),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.verified_user_outlined,
                          color: Color(0xFF4F7CFF),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    "Add Vehicle",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    "Add your vehicle details\nfor faster bookings.",
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 35),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),

                    decoration: BoxDecoration(
                      color: const Color(0xFF11151E),
                      borderRadius: BorderRadius.circular(28),

                      border: Border.all(color: const Color(0xFF242C3B)),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.35),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Vehicle Number",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),

                          decoration: BoxDecoration(
                            color: const Color(0xFF0D1118),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xFF2C3550)),
                          ),

                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1B2233),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.directions_car_filled,
                                  color: Color(0xFF4F7CFF),
                                ),
                              ),

                              const SizedBox(width: 15),

                              Expanded(
                                child: TextField(
                                  controller: numberController,
                                  textCapitalization:
                                      TextCapitalization.characters,

                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                  ),

                                  decoration: const InputDecoration(
                                    border: InputBorder.none,

                                    hintText: "KL01AB1234",

                                    hintStyle: TextStyle(color: Colors.white38),
                                  ),
                                ),
                              ),

                              Text(
                                "${numberController.text.length}/15",
                                style: const TextStyle(color: Colors.white38),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFF4F7CFF),
                              size: 18,
                            ),

                            const SizedBox(width: 8),

                            Text(
                              "Enter your registration number",
                              style: TextStyle(
                                color: Colors.white.withOpacity(.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  const Text(
                    "Vehicle Type",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        type = "FOUR_WHEELER";
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: const Color(0xFF0D1118),

                        borderRadius: BorderRadius.circular(22),

                        border: Border.all(
                          color: type == "FOUR_WHEELER"
                              ? const Color(0xFF4F7CFF)
                              : const Color(0xFF2A3243),
                          width: 2,
                        ),

                        boxShadow: type == "FOUR_WHEELER"
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF4F7CFF,
                                  ).withOpacity(.25),
                                  blurRadius: 18,
                                ),
                              ]
                            : [],
                      ),

                      child: Row(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B2233),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.directions_car_filled,
                              color: Color(0xFF4F7CFF),
                              size: 30,
                            ),
                          ),

                          const SizedBox(width: 18),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Four Wheeler",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(height: 6),

                                Text(
                                  "Car, SUV, Van etc.",
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ],
                            ),
                          ),

                          Icon(
                            type == "FOUR_WHEELER"
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: const Color(0xFF4F7CFF),
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        type = "TWO_WHEELER";
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: const Color(0xFF0D1118),

                        borderRadius: BorderRadius.circular(22),

                        border: Border.all(
                          color: type == "TWO_WHEELER"
                              ? const Color(0xFF4F7CFF)
                              : const Color(0xFF2A3243),
                          width: 2,
                        ),

                        boxShadow: type == "TWO_WHEELER"
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF4F7CFF,
                                  ).withOpacity(.25),
                                  blurRadius: 18,
                                ),
                              ]
                            : [],
                      ),

                      child: Row(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B2233),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.two_wheeler,
                              color: Color(0xFF4F7CFF),
                              size: 30,
                            ),
                          ),

                          const SizedBox(width: 18),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Two Wheeler",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(height: 6),

                                Text(
                                  "Bike, Scooter, Moped etc.",
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ],
                            ),
                          ),

                          Icon(
                            type == "TWO_WHEELER"
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: const Color(0xFF4F7CFF),
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 60,

                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4F7CFF), Color(0xFF6A5CFF)],
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Color(0x554F7CFF),
                            blurRadius: 18,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),

                      child: ElevatedButton(
                        onPressed: isLoading ? null : addVehicle,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),

                        child: isLoading
                            ? const SizedBox(
                                width: 26,
                                height: 26,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Add Vehicle",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),

                                  SizedBox(width: 10),

                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
