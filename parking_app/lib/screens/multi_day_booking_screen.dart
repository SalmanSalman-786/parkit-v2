import 'package:flutter/material.dart';
import 'package:parking_app/theme/app_theme.dart';
import 'package:parking_app/utils/app_logger.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'booking_success_screen.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'add_vehicle_screen.dart';
import 'dart:convert';

class MultiDayBookingScreen extends StatefulWidget {
  final Map parking;

  const MultiDayBookingScreen({super.key, required this.parking});

  @override
  _MultiDayBookingScreenState createState() => _MultiDayBookingScreenState();
}

class _MultiDayBookingScreenState extends State<MultiDayBookingScreen> {
  List vehicles = [];
  String? selectedVehicleNumber;
  String? selectedVehicleType;
  late Razorpay razorpay;

  Map<String, dynamic>? bookingData;

  DateTime selectedStartDate = DateTime.now();

  DateTime selectedEndDate = DateTime.now();

  bool isLoading = false;
  bool showSlots = false;
  bool isPaymentLoading = false;

  int occupied = 0;
  int available = 0;
  int capacity = 0;

  Map<String, dynamic>? pricePreview;

  double bookingFee = 0;
  double assuranceDeposit = 0;
  double totalAmount = 0;

  DateTime? selectedStart;

  final GlobalKey availabilityKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    loadVehicles();

    razorpay = Razorpay();

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);
  }

  // 🚗 LOAD VEHICLES
  void loadVehicles() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString("userId");

    if (userId == null) return;

    var user = await ApiService.getUser(userId);

    if (!mounted) return;

    setState(() {
      vehicles = user?['vehicles'] ?? [];
    });
  }

  // 🧠 FORMAT DATE
  String formatDate(DateTime dt) {
    return "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
  }

  DateTime get bookingWindowStart {
    return DateTime.parse(widget.parking["bookingWindowStart"]);
  }

  DateTime get bookingWindowEnd {
    return DateTime.parse(widget.parking["bookingWindowEnd"]);
  }

  // 🧠 GET START DATETIME
  DateTime getStartDateTime() {
    return selectedStart!;
  }

  // 🧠 GET END
  DateTime getEndDateTime() {
    return DateTime(
      selectedEndDate.year,
      selectedEndDate.month,
      selectedEndDate.day,
      23,
      59,
    );
  }

  Future<void> joinWaitlist() async {
    var result = await ApiService.joinWaitlist(
      parkingId: widget.parking['id'],
      vehicleType: selectedVehicleType!,
      bookingDate: selectedStartDate,
    );

    if (result == null) {
      showMessage("Failed to join waitlist");
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Added To Waitlist"),
        content: Text("Your queue position is #${result['queuePosition']}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  // 🔥 CHECK AVAILABILITY
  void checkAvailability() async {
    if (selectedVehicleNumber == null ||
        selectedVehicleType == null ||
        selectedStart == null) {
      showMessage("Fill all fields");
      return;
    }

    DateTime start = getStartDateTime();
    DateTime end = getEndDateTime();

    if (start.isBefore(DateTime.now())) {
      showMessage("Cannot select past time");
      return;
    }

    setState(() {
      isLoading = true;
      showSlots = false;
    });

    // var breakdown = await ApiService.getAvailabilityForDate(
    //   parkingId: widget.parking['id'],
    //   vehicleType: selectedVehicleType!,
    //   date: selectedStartDate,
    // );
    var breakdown = await ApiService.getAvailabilityForRange(
      parkingId: widget.parking['id'],
      vehicleType: selectedVehicleType!,
      startTime: start,
      endTime: end,
    );

    if (breakdown == null) {
      setState(() {
        isLoading = false;
      });

      showMessage("Unable to load availability");
      return;
    }

    var price = await ApiService.getPricePreview(
      parkingId: widget.parking['id'],
      vehicleType: selectedVehicleType!,
      startTime: start,
      endTime: end,
    );

    setState(() {
      capacity = breakdown["bookingCapacity"] ?? 0;
      available = breakdown["remainingBookingCapacity"] ?? 0;
      occupied = capacity - available;

      if (!(breakdown["available"] ?? false)) {
        isLoading = false;
        showSlots = false;

        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text("Slots Full"),
            content: Text(
              "Booking is unavailable.\n\nBlocked Date: ${breakdown["blockedDate"]}\n\nWould you like to be notified when a slot becomes available?",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await joinWaitlist();
                },
                child: Text("Notify Me"),
              ),
            ],
          ),
        );

        return;
      }

      if (price != null) {
        bookingFee = (price["bookingFee"] ?? 0).toDouble();

        assuranceDeposit = (price["assuranceDeposit"] ?? 0).toDouble();

        totalAmount = (price["totalAmount"] ?? 0).toDouble();

        pricePreview = price;
      }

      isLoading = false;
      showSlots = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Scrollable.ensureVisible(
          availabilityKey.currentContext!,
          duration: Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      });
    });
  }

  // 🔔 MESSAGE
  void showMessage(String msg) {
    String message = msg.replaceFirst("Exception: ", "");

    if (message.startsWith("{")) {
      try {
        final body = jsonDecode(message);
        message = body["message"] ?? message;
      } catch (_) {}
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      setState(() => isPaymentLoading = true);

      bool verified = await ApiService.verifyPayment(
        orderId: response.orderId!,
        paymentId: response.paymentId!,
        signature: response.signature!,
      );

      if (!verified) {
        setState(() => isPaymentLoading = false);

        showMessage("Payment verification failed");

        return;
      }

      if (bookingData == null) {
        setState(() => isPaymentLoading = false);

        return;
      }

      // 🔥 CREATE BOOKING AFTER PAYMENT

      if (bookingData == null) {
        setState(() => isPaymentLoading = false);

        showMessage("Booking failed after payment");

        return;
      }

      await ApiService.confirmPayment(
        bookingId: bookingData!["bookingId"],
        paymentId: response.paymentId!,
        orderId: response.orderId!,
      );

      setState(() => isPaymentLoading = false);

      if (!mounted) return;

      // Wait for Razorpay activity to close completely
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              BookingSuccessScreen(booking: bookingData!, isMultiDay: true),
        ),
      );
    } catch (e, stackTrace) {
      setState(() => isPaymentLoading = false);

      AppLogger.debug("PAYMENT SUCCESS ERROR: $e");
      AppLogger.debug(stackTrace.toString());

      showMessage(e.toString());
    }
  }

  void handlePaymentError(PaymentFailureResponse response) {
    setState(() => isPaymentLoading = false);
    showMessage("Payment failed");
  }

  void handleExternalWallet(ExternalWalletResponse response) {
    showMessage("External wallet selected");
  }

  // 🚀 BOOK
  void book() async {
    if (isPaymentLoading) return;

    setState(() {
      isPaymentLoading = true;
    });

    if (selectedStart == null) {
      setState(() => isPaymentLoading = false);
      showMessage("Select start time");
      return;
    }

    DateTime start = getStartDateTime();
    DateTime end = getEndDateTime();

    var data = {
      "parkingId": widget.parking['id'],
      "vehicleNumber": selectedVehicleNumber,
      "vehicleType": selectedVehicleType,
      "startTime": start.toIso8601String(),
      "endTime": end.toIso8601String(),
    };

    String? error = await ApiService.validateBooking(data);

    if (error != null) {
      setState(() => isPaymentLoading = false);
      showMessage(error);
      return;
    }

    try {
      var booking = await ApiService.bookSlot(data);

      bookingData = booking;

      openCheckout(booking["bookingId"]);
    } catch (e) {
      setState(() => isPaymentLoading = false);

      showMessage(e.toString().replaceFirst("Exception: ", ""));
    }
  }

  Future<void> pickStartTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked == null) return;

    // Round to nearest 5 minutes
    int minute = picked.minute;
    int roundedMinute = ((minute + 4) ~/ 5) * 5;

    int hour = picked.hour;

    if (roundedMinute == 60) {
      roundedMinute = 0;
      hour++;
    }

    setState(() {
      selectedStart = DateTime(
        selectedStartDate.year,
        selectedStartDate.month,
        selectedStartDate.day,
        hour,
        roundedMinute,
      );
    });

    if (selectedStart!.isBefore(DateTime.now())) {
      showMessage("Please select a future time");

      setState(() {
        selectedStart = null;
      });

      return;
    }
  }

  void openCheckout(String bookingId) async {
    try {
      final order = await ApiService.createOrder(bookingId);
      final prefs = await SharedPreferences.getInstance();

      String phone = prefs.getString("phone") ?? "";

      var options = {
        'key': 'rzp_test_TEZ7DpVh5X4789',
        'amount': order['amount'],
        'name': 'ParkIt',
        'description': 'Parking Booking',
        'order_id': order['id'],
        'prefill': {'contact': phone},
      };

      razorpay.open(options);
    } catch (e) {
      setState(() => isPaymentLoading = false);

      showMessage("Payment initialization failed");
    }
  }

  @override
  void dispose() {
    razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF050B18),
      appBar: AppBar(
        backgroundColor: Color(0xFF050B18),
        elevation: 0,

        iconTheme: IconThemeData(color: Colors.white),

        title: Text("Multi-Day Booking", style: TextStyle(color: Colors.white)),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                height: 210,

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),

                  image: DecorationImage(
                    image: AssetImage("assets/images/parking_detail.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),

                child: Container(
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),

                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,

                      colors: [
                        Color(0xFF071325),
                        Color(0xE6071325),
                        Colors.transparent,
                      ],
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,

                    children: [
                      Container(
                        height: 42,
                        width: 42,

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            colors: [AppTheme.purple, AppTheme.cyan],
                          ),
                        ),

                        child: Center(
                          child: Text(
                            "P",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 10),

                      Text(
                        widget.parking["name"] ?? "Parking",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 4),

                      Text(
                        widget.parking["location"] ?? "",
                        style: TextStyle(color: Colors.white70),
                      ),

                      SizedBox(height: 10),

                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Text(
                              "✓ VERIFIED",
                              style: TextStyle(
                                color: AppTheme.cyan,
                                fontSize: 10,
                              ),
                            ),
                          ),

                          SizedBox(width: 6),

                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Text(
                              "OPEN NOW",
                              style: TextStyle(
                                color: AppTheme.purple,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: AppTheme.cyan.withOpacity(.08),
                  border: Border.all(color: AppTheme.cyan.withOpacity(.15)),
                ),

                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppTheme.cyan),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        "Booking available from ${widget.parking["bookingWindowStart"]} to ${widget.parking["bookingWindowEnd"]}",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              // 🚗 VEHICLE
              Container(
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),

                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF071325), Color(0xFF0B1A33)],
                  ),

                  border: Border.all(color: Colors.white.withOpacity(.06)),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🚗 VEHICLE DROPDOWN
                    Text(
                      "SELECT VEHICLE",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 6),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),

                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF0B1020), Color(0xFF101C38)],
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(.06),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: DropdownButtonFormField<String>(
                        iconEnabledColor: AppTheme.cyan,
                        dropdownColor: Color(0xFF141414),

                        decoration: InputDecoration(border: InputBorder.none),

                        style: TextStyle(color: Colors.white),

                        hint: Text(
                          "Select Vehicle",
                          style: TextStyle(color: Colors.grey),
                        ),

                        value: selectedVehicleNumber,

                        items: vehicles.map<DropdownMenuItem<String>>((v) {
                          return DropdownMenuItem(
                            value: v['vehicleNumber'],

                            child: Text(
                              "${v['vehicleNumber']} (${v['type']})",
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }).toList(),

                        onChanged: (val) {
                          var v = vehicles.firstWhere(
                            (e) => e['vehicleNumber'] == val,
                          );

                          setState(() {
                            selectedVehicleNumber = val;
                            selectedVehicleType = v['type'];
                          });
                        },
                      ),
                    ),

                    SizedBox(height: 4),

                    // 🔥 ALWAYS SHOW ADD VEHICLE BUTTON
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.purple.withOpacity(.15),
                              AppTheme.cyan.withOpacity(.10),
                            ],
                          ),
                          border: Border.all(
                            color: AppTheme.purple.withOpacity(.15),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),

                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddVehicleScreen(),
                              ),
                            );

                            loadVehicles();
                          },

                          icon: Icon(Icons.add, color: AppTheme.cyan),

                          label: Text(
                            "Add Vehicle",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                margin: EdgeInsets.only(top: 20),
                padding: EdgeInsets.all(16),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),

                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF071325), Color(0xFF0B1A33)],
                  ),

                  border: Border.all(color: Colors.white.withOpacity(.06)),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_month, color: Colors.white),

                        SizedBox(width: 10),

                        Text(
                          "BOOKING SCHEDULE",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              var picked = await showDatePicker(
                                context: context,
                                initialDate: selectedStartDate,
                                firstDate: bookingWindowStart,
                                lastDate: bookingWindowEnd,
                              );

                              if (picked != null) {
                                setState(() {
                                  selectedStartDate = picked;

                                  if (selectedEndDate.isBefore(
                                    selectedStartDate,
                                  )) {
                                    selectedEndDate = selectedStartDate;
                                  }

                                  selectedStart = null;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.05),
                                ),
                              ),

                              child: Column(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    color: AppTheme.cyan,
                                  ),

                                  const SizedBox(height: 8),

                                  const Text(
                                    "START DATE",
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    formatDate(selectedStartDate),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: GestureDetector(
                            onTap: pickStartTime,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.05),
                                ),
                              ),

                              child: Column(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    color: AppTheme.purple,
                                  ),

                                  const SizedBox(height: 8),

                                  const Text(
                                    "START TIME",
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    selectedStart == null
                                        ? "Select"
                                        : TimeOfDay.fromDateTime(
                                            selectedStart!,
                                          ).format(context),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              var picked = await showDatePicker(
                                context: context,
                                initialDate: selectedEndDate,
                                firstDate: selectedStartDate,
                                lastDate: bookingWindowEnd,
                              );

                              if (picked != null) {
                                setState(() {
                                  selectedEndDate = picked;
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.05),
                                ),
                              ),

                              child: Column(
                                children: [
                                  Icon(
                                    Icons.event_available,
                                    color: AppTheme.purple,
                                  ),

                                  const SizedBox(height: 8),

                                  const Text(
                                    "END DATE",
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    formatDate(selectedEndDate),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Container(
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),

                        gradient: const LinearGradient(
                          colors: [Color(0xFF0B1020), Color(0xFF101C38)],
                        ),

                        border: Border.all(
                          color: Colors.white.withOpacity(.06),
                        ),
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.event_note,
                                color: AppTheme.cyan,
                                size: 18,
                              ),

                              const SizedBox(width: 8),

                              const Text(
                                "BOOKING SUMMARY",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Start",
                                style: TextStyle(color: Colors.white70),
                              ),

                              Text(
                                selectedStart == null
                                    ? "--"
                                    : "${formatDate(selectedStart!)}  ${TimeOfDay.fromDateTime(selectedStart!).format(context)}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "End",
                                style: TextStyle(color: Colors.white70),
                              ),

                              Text(
                                "${formatDate(selectedEndDate)}  11:59 PM",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const Divider(color: Colors.white24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Duration",
                                style: TextStyle(color: Colors.white70),
                              ),

                              Text(
                                "${selectedEndDate.difference(selectedStartDate).inDays + 1} Day(s)",
                                style: TextStyle(
                                  color: AppTheme.cyan,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,

                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),

                          gradient: LinearGradient(
                            colors: [AppTheme.cyan, AppTheme.purple],
                          ),
                        ),

                        child: ElevatedButton.icon(
                          onPressed: checkAvailability,

                          icon: isLoading
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  Icons.search,
                                  color: Colors.white,
                                  size: 18,
                                ),

                          label: Text(
                            isLoading ? "Checking..." : "CHECK AVAILABILITY",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: .5,
                            ),
                          ),

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // We'll add schedule items here
                  ],
                ),
              ),

              SizedBox(height: 10),

              if (showSlots)
                Container(
                  key: availabilityKey,
                  margin: EdgeInsets.all(10),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),

                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,

                      colors: [Color(0xFF071325), Color(0xFF0B1A33)],
                    ),

                    border: Border.all(color: AppTheme.cyan.withOpacity(.10)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.bolt, color: AppTheme.cyan, size: 18),

                          SizedBox(width: 8),

                          Text(
                            "LIVE AVAILABILITY",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10),

                      if (selectedVehicleType == "FOUR_WHEELER")
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      height: 42,
                                      width: 42,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            AppTheme.cyan.withOpacity(.25),
                                            AppTheme.purple.withOpacity(.15),
                                          ],
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.directions_car,
                                        color: AppTheme.cyan,
                                        size: 20,
                                      ),
                                    ),

                                    SizedBox(width: 12),

                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "CARS",
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),

                                        Text(
                                          "$available Available",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "$available",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    Text(
                                      "/ $capacity Slots",
                                      style: TextStyle(color: Colors.white60),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            SizedBox(height: 12),

                            LinearProgressIndicator(
                              value: capacity == 0 ? 0 : available / capacity,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(10),
                              backgroundColor: Colors.white12,
                              valueColor: AlwaysStoppedAnimation(AppTheme.cyan),
                            ),

                            SizedBox(height: 8),

                            Text(
                              "${capacity == 0 ? 0 : ((available / capacity) * 100).toInt()}% Available",
                              style: TextStyle(
                                color: AppTheme.cyan,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      if (selectedVehicleType == "TWO_WHEELER")
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  height: 42,
                                  width: 42,

                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.purple.withOpacity(.25),
                                        AppTheme.cyan.withOpacity(.15),
                                      ],
                                    ),
                                  ),

                                  child: Icon(
                                    Icons.two_wheeler,
                                    color: AppTheme.purple,
                                    size: 20,
                                  ),
                                ),

                                SizedBox(width: 12),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "BIKES",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),

                                    Text(
                                      "$available Available",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "$available",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Text(
                                  "/ $capacity Slots",
                                  style: TextStyle(color: Colors.white60),
                                ),
                              ],
                            ),
                          ],
                        ),
                      SizedBox(height: 12),

                      LinearProgressIndicator(
                        value: capacity == 0 ? 0 : available / capacity,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(10),
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(AppTheme.cyan),
                      ),

                      SizedBox(height: 8),

                      Text(
                        "${capacity == 0 ? 0 : ((available / capacity) * 100).toInt()}% Available",
                        style: TextStyle(
                          color: AppTheme.cyan,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),

                      if (pricePreview != null)
                        Container(
                          margin: EdgeInsets.only(top: 15),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),

                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,

                              colors: [Color(0xFF0B1020), Color(0xFF101C38)],
                            ),

                            border: Border.all(
                              color: Colors.white.withOpacity(.06),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet,
                                    color: AppTheme.purple,
                                    size: 18,
                                  ),

                                  SizedBox(width: 8),

                                  Text(
                                    "PRICE BREAKDOWN",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Booking Fee",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  Text(
                                    "₹${bookingFee.toStringAsFixed(0)}",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),

                              SizedBox(height: 8),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Assurance Deposit",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  Text(
                                    "₹${assuranceDeposit.toStringAsFixed(0)}",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ],
                              ),

                              Divider(color: Colors.white24),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "TOTAL AMOUNT",
                                    style: TextStyle(
                                      color: AppTheme.cyan,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    "₹${totalAmount.toStringAsFixed(0)}",
                                    style: TextStyle(
                                      color: AppTheme.cyan,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 22,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                      SizedBox(
                        width: double.infinity,
                        height: 58,

                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),

                            gradient: LinearGradient(
                              colors: [AppTheme.cyan, AppTheme.purple],
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.purple.withOpacity(.25),
                                blurRadius: 20,
                                spreadRadius: 1,
                              ),
                            ],
                          ),

                          child: ElevatedButton.icon(
                            onPressed: isPaymentLoading ? null : book,

                            icon: isPaymentLoading
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(Icons.payment, color: Colors.white),

                            label: Text(
                              isPaymentLoading
                                  ? "Processing..."
                                  : "Confirm Booking",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12),

                      Text(
                        "🔒 Secure Payment • 100% Safe & Verified",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
