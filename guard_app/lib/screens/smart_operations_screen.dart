import 'package:flutter/material.dart';
import 'package:guard_app/screens/qr_payment_screen.dart';
import 'package:guard_app/utils/app_logger.dart';
import 'package:guard_app/utils/vehicle_number_validator.dart';
import 'walkin_screen.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'scan_vehicle_screen.dart';
import 'ocr_service.dart';
import '../models/scan_result.dart';
import '../services/image_crop_service.dart';
import '../widgets/ocr_confirmation_dialog.dart';
import 'dart:convert';

class SmartOperationsScreen extends StatefulWidget {
  const SmartOperationsScreen({super.key});

  @override
  State<SmartOperationsScreen> createState() => _SmartOperationsScreenState();
}

class _SmartOperationsScreenState extends State<SmartOperationsScreen> {
  final TextEditingController vehicleController = TextEditingController();

  String? parkingId;

  bool isLoading = false;

  Map<String, dynamic>? booking;

  String? action;

  String? currentBookingId;
  String? currentVehicleNumber;

  double? currentAmount;
  double? currentFine;
  double? currentTotal;
  String? currentType;

  @override
  void initState() {
    super.initState();

    loadParking();
  }

  Future<void> loadParking() async {
    final prefs = await SharedPreferences.getInstance();

    parkingId = prefs.getString("parkingId");

    if (mounted) {
      setState(() {});
    }
  }

  void showMessage(String msg) {
    if (!mounted) return;

    String message = msg.replaceFirst("Exception: ", "");

    if (message.startsWith("{")) {
      try {
        final body = jsonDecode(message);
        message = body["message"] ?? message;
      } catch (_) {}
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> startExitPayment(String bookingId) async {
    // Create payment link
    final link = await ApiService.createExitPaymentLink(bookingId);
    if (!mounted) return;

    // Open QR screen and wait until it closes
    final bool? paymentSuccess = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => QRPaymentScreen(
          bookingId: bookingId,
          qrUrl: link["short_url"],
          amount: currentTotal!,
        ),
      ),
    );

    AppLogger.debug("QR payment result: $paymentSuccess");

    // User cancelled or payment not completed
    if (paymentSuccess != true) {
      return;
    }

    // Payment completed -> Mark exit
    final result = await ApiService.markExitByVehicle(
      currentVehicleNumber!,
      parkingId!,
      "ONLINE",
    );

    if (!mounted) return;

    // Show receipt
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Payment Receipt"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Vehicle : $currentVehicleNumber"),
            Text("Booking : $currentBookingId"),
            Text("Type : $currentType"),

            const Divider(),

            Text("Parking Fee : ₹$currentAmount"),
            Text("Fine : ₹$currentFine"),

            const Divider(),

            Text(
              "Total Paid : ₹$currentTotal",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            const Text("Payment Mode : ONLINE"),

            if (result["message"] != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  result["message"],
                  style: const TextStyle(color: Colors.green),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              setState(() {
                booking = null;
                action = null;
                vehicleController.clear();
              });
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> scanVehicle() async {
    final ScanResult? result = await Navigator.push<ScanResult>(
      context,
      MaterialPageRoute(builder: (_) => const ScanVehicleScreen()),
    );

    if (result == null) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Crop the image using the guide rectangle
      final croppedImage = await ImageCropService.cropImage(result);

      AppLogger.debug("Image cropped successfully");

      // Read vehicle number from cropped image
      final vehicleNumber = await OCRService.readVehicleNumber(croppedImage);

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      if (vehicleNumber == null) {
        showMessage("Vehicle number not detected.");
        return;
      }

      final confirmedVehicle = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => OCRConfirmationDialog(vehicleNumber: vehicleNumber),
      );

      if (confirmedVehicle == null) {
        // Guard selected Retake
        await scanVehicle();
        return;
      }

      vehicleController.text = confirmedVehicle;

      await searchVehicle();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(e.toString());
    }
  }

  Future<void> searchVehicle() async {
    if (parkingId == null) {
      showMessage("Parking not selected");
      return;
    }

    if (vehicleController.text.trim().isEmpty) {
      showMessage("Enter vehicle number");
      return;
    }

    // ✅ Validate vehicle number before calling backend
    final validation = VehicleNumberValidator.validate(
      vehicleController.text.trim(),
    );

    if (validation == VehicleValidationResult.invalid) {
      showMessage("Invalid vehicle number");
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.lookupVehicleOperation(
        vehicleNumber: vehicleController.text.trim().toUpperCase().replaceAll(
          " ",
          "",
        ),
        parkingId: parkingId!,
      );

      if (!mounted) return;

      setState(() {
        action = result["action"];
        booking = result["bookingDetails"];
        isLoading = false;
      });

      // WALK-IN
      if (action == "WALKIN") {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                WalkInScreen(vehicleNumber: result["vehicleNumber"]),
          ),
        );
      }
    } catch (e, stackTrace) {
      AppLogger.error("Failed to search vehicle", e, stackTrace);

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(e.toString());
    }
  }

  Future<void> performAction() async {
    if (booking == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      if (action == "ENTRY") {
        await ApiService.markEntryByVehicle(
          vehicleController.text.trim().toUpperCase(),
          parkingId!,
        );

        if (!mounted) return;

        showMessage("Entry marked successfully");
      } else {
        await showExitDialog(vehicleController.text.trim().toUpperCase());

        if (!mounted) return;

        setState(() {
          isLoading = false;
        });

        return;
      }

      setState(() {
        booking = null;
        action = null;
        vehicleController.clear();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(e.toString());
    }
  }

  Future<void> performExit(String mode) async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.markExitByVehicle(
        vehicleController.text.trim().toUpperCase(),
        parkingId!,
        mode,
      );

      if (!mounted) return;

      showMessage(result["message"] ?? "Exit completed");

      setState(() {
        booking = null;

        action = null;

        vehicleController.clear();

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(e.toString());
    }
  }

  Future<void> showExitDialog(String vehicle) async {
    final preview = await ApiService.getExitPreview(vehicle, parkingId!);
    if (!mounted) return;

    String type = preview["type"] ?? "";
    double amount = (preview["amount"] ?? 0).toDouble();
    double fine = (preview["fine"] ?? 0).toDouble();
    double total = (preview["total"] ?? 0).toDouble();

    // BOOKING + NO FINE
    if (type == "BOOKING" && fine <= 0) {
      final res = await ApiService.markExitByVehicle(
        vehicle,
        parkingId!,
        "PREPAID",
      );

      showMessage(
        "Exit Completed ✅\n"
        "Amount: ₹${res['amount']}",
      );

      setState(() {
        vehicleController.clear();
        booking = null;
        action = null;
      });

      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Payment Required"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Vehicle : ${preview["vehicleNumber"]}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Text("Type : ${preview["type"]}"),

            const SizedBox(height: 10),

            Text("Parking Fee : ₹$amount"),

            Text("Fine : ₹$fine"),

            const Divider(),

            Text(
              "Total : ₹$total",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("CANCEL"),
          ),

          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              await ApiService.markExitByVehicle(vehicle, parkingId!, "CASH");
              if (!mounted) return;
              setState(() {
                vehicleController.clear();
                booking = null;
                action = null;
              });

              double amount = (preview["amount"] ?? 0).toDouble();
              double fine = (preview["fine"] ?? 0).toDouble();
              double total = (preview["total"] ?? 0).toDouble();

              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Receipt"),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Vehicle : $vehicle"),
                      Text("Parking Fee : ₹$amount"),
                      Text("Fine : ₹$fine"),
                      const Divider(),
                      Text(
                        "Total Paid : ₹$total",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Text("Payment Mode : CASH"),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text("OK"),
                    ),
                  ],
                ),
              );
            },
            child: const Text("CASH"),
          ),

          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              currentBookingId = preview["bookingId"];

              currentVehicleNumber = vehicle;

              currentAmount = (preview["amount"] ?? 0).toDouble();

              currentFine = (preview["fine"] ?? 0).toDouble();

              currentTotal = (preview["total"] ?? 0).toDouble();

              currentType = preview["type"];

              await startExitPayment(currentBookingId!);
            },
            child: const Text("ONLINE"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    vehicleController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,

        surfaceTintColor: Colors.transparent,

        elevation: 0,

        title: const Text(
          "Guard Terminal",
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),

        iconTheme: const IconThemeData(color: Color(0xFF3F51F5)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            Container(
              height: 180,

              width: double.infinity,

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),

                gradient: const LinearGradient(
                  colors: [Color(0xFF3F51F5), Color(0xFF00BCD4)],
                ),
              ),

              child: const Padding(
                padding: EdgeInsets.all(24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                  children: [
                    Icon(Icons.local_parking, color: Colors.white, size: 42),

                    Text(
                      "Smart Operations",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      "Search • Scan • Entry • Exit",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(22),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),

                    blurRadius: 15,

                    offset: const Offset(0, 5),
                  ),
                ],
              ),

              child: Column(
                children: [
                  TextField(
                    controller: vehicleController,

                    textCapitalization: TextCapitalization.characters,

                    decoration: InputDecoration(
                      hintText: "KL01AB1234",

                      prefixIcon: const Icon(Icons.directions_car),

                      suffixIcon: IconButton(
                        onPressed: scanVehicle,
                        icon: const Icon(Icons.camera_alt),
                      ),

                      filled: true,

                      fillColor: Colors.grey.shade100,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),

                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,

                    height: 55,

                    child: ElevatedButton(
                      onPressed: isLoading ? null : searchVehicle,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3F51F5),

                        foregroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),

                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Search Vehicle",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            if (booking != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking!["vehicleNumber"] ?? "",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text("Phone : ${booking!["phoneNumber"] ?? "-"}"),

                    Text("Vehicle : ${booking!["vehicleType"] ?? "-"}"),

                    Text("Parking : ${booking!["parkingName"] ?? "-"}"),

                    Text("Status : ${booking!["status"] ?? "-"}"),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: action == "ENTRY"
                              ? Colors.green
                              : Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: isLoading ? null : performAction,
                        child: Text(
                          action == "ENTRY" ? "Mark Entry" : "Mark Exit",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              const Center(
                child: Text(
                  "Search a vehicle to continue",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
