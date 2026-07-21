import 'package:flutter/material.dart';
import 'package:parking_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List bookedBookings = [];
  List activeBookings = [];
  int selectedTab = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> navigateToParking(String location) async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(location)}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  // 📄 LOAD BOOKINGS
  void loadBookings() async {
    try {
      setState(() => isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString("userId");

      if (userId == null) {
        setState(() => isLoading = false);
        return;
      }

      var data = await ApiService.getUserBookings(userId);

      if (!mounted) return;

      // 🔥 FILTER ACTIVE BOOKINGS
      data = data
          .where((b) => b['status'] == "BOOKED" || b['status'] == "ACTIVE")
          .toList();

      setState(() {
        bookedBookings = data.where((b) => b['status'] == "BOOKED").toList();

        activeBookings = data.where((b) => b['status'] == "ACTIVE").toList();

        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      showMessage("Failed to load bookings");
    }
  }

  // 📅 SAFE DATE FORMAT
  String formatDate(String? dateStr) {
    try {
      if (dateStr == null) return "-";
      DateTime dt = DateTime.parse(dateStr);
      return DateFormat("d MMM, h:mm a").format(dt);
    } catch (e) {
      return "-";
    }
  }

  String getRemainingTime(String endTime) {
    try {
      DateTime end = DateTime.parse(endTime);

      Duration diff = end.difference(DateTime.now());

      if (diff.isNegative) {
        return "Expired";
      }

      int hours = diff.inHours;
      int minutes = diff.inMinutes % 60;

      return "${hours}h ${minutes}m remaining";
    } catch (e) {
      return "-";
    }
  }

  // 🔔 MESSAGE
  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget refundRow(String title, dynamic amount, {bool isTotal = false}) {
    final value = (amount ?? 0).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Text(
            "₹${value.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal ? Colors.green : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> showCancelConfirmation(String bookingId) async {
    try {
      final preview = await ApiService.getCancelPreview(bookingId);

      if (!mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text("Cancel Booking"),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Are you sure you want to cancel this booking?",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Refund Summary",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),

                const SizedBox(height: 12),

                refundRow("Booking Fee Paid", preview["bookingFee"]),

                refundRow("Booking Fee Refund", preview["bookingFeeRefund"]),

                const SizedBox(height: 8),

                refundRow(
                  "Assurance Deposit Paid",
                  preview["assuranceDeposit"],
                ),

                refundRow(
                  "Assurance Deposit Refund",
                  preview["assuranceDepositRefund"],
                ),

                const Divider(height: 28),

                refundRow(
                  "Total Refund",
                  preview["totalRefund"],
                  isTotal: true,
                ),

                const SizedBox(height: 14),

                Text(
                  preview["message"] ?? "",
                  style: const TextStyle(color: Colors.blueGrey),
                ),

                const SizedBox(height: 16),

                const Text(
                  "This action cannot be undone.",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Keep Booking"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Cancel Booking"),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        final res = await ApiService.cancelBooking(bookingId);

        if (!mounted) return;

        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text("Booking Cancelled"),
              ],
            ),
            content: Text(res),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );

        loadBookings();
      }
    } catch (e) {
      showMessage("Unable to load cancellation details");
    }
  }

  // ❌ CANCEL BOOKING
  Future<void> cancelBooking(String bookingId) async {
    try {
      String res = await ApiService.cancelBooking(bookingId);

      showMessage(res);

      loadBookings();
    } catch (e) {
      showMessage("Cancel failed");
    }
  }

  // 🎨 STATUS COLOR
  Color getStatusColor(String status) {
    switch (status) {
      case "CANCELLED":
        return Colors.red;
      case "ACTIVE":
        return Colors.orange;
      case "COMPLETED":
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.cyan),
          SizedBox(width: 10),

          Text(
            "$label: ",
            style: GoogleFonts.poppins(color: Colors.white60, fontSize: 13),
          ),

          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBookingCard(Map<String, dynamic> b) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      padding: EdgeInsets.all(14),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.cyan.withOpacity(.08),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],

        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [Color(0xFF071325), Color(0xFF0B1A33)],
        ),

        border: Border.all(color: AppTheme.cyan.withOpacity(.08)),
      ),

      child: Column(
        children: [
          // HEADER GOES HERE
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),

                child:
                    b['parkingImageUrl'] != null &&
                        b['parkingImageUrl'].toString().isNotEmpty
                    ? Image.network(
                        b['parkingImageUrl'].startsWith("http")
                            ? b['parkingImageUrl']
                            : "${ApiService.serverUrl}${b['parkingImageUrl']}",
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Image.asset(
                            "assets/images/parking_detail.jpg",
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                          );
                        },
                      )
                    : Image.asset(
                        "assets/images/parking_detail.jpg",
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
              ),

              SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      b['parkingName'] ?? "Parking",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 4),

                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: Colors.white54,
                          size: 14,
                        ),

                        SizedBox(width: 4),

                        Expanded(
                          child: Text(
                            b['location'] ?? "Location",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,

                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),

                decoration: BoxDecoration(
                  color: b['status'] == "ACTIVE"
                      ? Colors.green.withOpacity(.18)
                      : AppTheme.purple.withOpacity(.18),

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  b['status'],
                  style: TextStyle(
                    color: b['status'] == "ACTIVE"
                        ? Colors.greenAccent
                        : AppTheme.purple,

                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          if (b['status'] == "ACTIVE")
            Row(
              children: [
                Icon(Icons.access_time, color: AppTheme.cyan, size: 16),

                SizedBox(width: 6),

                Text(
                  getRemainingTime(b['endTime']),
                  style: TextStyle(
                    color: AppTheme.cyan,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

          SizedBox(height: 12),

          Row(
            children: [
              Icon(Icons.directions_car, color: Colors.white54, size: 14),

              SizedBox(width: 6),

              Expanded(
                child: Text(
                  b['vehicleNumber'] ?? "-",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),

              Text(
                "₹${b['amount']}",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),

          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: Colors.white54,
                size: 14,
              ),

              SizedBox(width: 6),

              Expanded(
                child: Text(
                  "${formatDate(b['startTime'])}  →  ${formatDate(b['endTime'])}",
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
            ],
          ),
          SizedBox(height: 14),

          Divider(color: Colors.white10, height: 24),

          if (b['status'] == "ACTIVE")
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  navigateToParking(b['location'] ?? "");
                },
                icon: Icon(Icons.navigation, size: 16),
                label: Text("Navigate"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.cyan,
                  side: BorderSide(color: AppTheme.cyan.withOpacity(.5)),
                ),
              ),
            ),
          if (b['status'] == "BOOKED")
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      navigateToParking(b['location'] ?? "");
                    },
                    icon: Icon(Icons.navigation, size: 16),
                    label: Text("Navigate"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.cyan,
                      side: BorderSide(color: AppTheme.cyan.withOpacity(.5)),
                    ),
                  ),
                ),

                SizedBox(width: 10),

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await showCancelConfirmation(b['bookingId']);
                    },
                    icon: Icon(Icons.close, size: 16),
                    label: Text("Cancel"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.purple,
                      side: BorderSide(color: AppTheme.purple.withOpacity(.5)),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget infoTile(IconData icon, String title, String value) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.all(4),
        padding: EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Color(0xFF1D1D1D),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white10),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppTheme.cyan),

            SizedBox(height: 10),

            Text(
              title,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
            ),

            SizedBox(height: 4),

            Text(
              title == "Booking ID"
                  ? "#${value.length > 8 ? value.substring(0, 8) : value}"
                  : value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF050B18),
      appBar: AppBar(
        backgroundColor: Color(0xFF050B18),
        elevation: 0,

        title: Text(
          "My Bookings",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppTheme.cyan),
            onPressed: loadBookings,
          ),
        ],
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator(color: AppTheme.cyan))
          : bookedBookings.isEmpty && activeBookings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_parking_rounded,
                    size: 70,
                    color: AppTheme.cyan,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "No Bookings Found",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                loadBookings();
              },

              child: Builder(
                builder: (context) {
                  final currentList = selectedTab == 0
                      ? bookedBookings
                      : activeBookings;

                  return Column(
                    children: [
                      Container(
                        margin: EdgeInsets.fromLTRB(16, 10, 16, 12),
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),

                          gradient: LinearGradient(
                            colors: [AppTheme.cyan, AppTheme.purple],
                          ),
                        ),

                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.event_available,
                                    color: Colors.white,
                                    size: 18,
                                  ),

                                  SizedBox(height: 6),

                                  Text(
                                    "${activeBookings.length}",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                    "Active",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Container(
                              width: 1,
                              height: 50,
                              color: Colors.white24,
                            ),

                            Expanded(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.schedule,
                                    color: Colors.white,
                                    size: 18,
                                  ),

                                  SizedBox(height: 6),

                                  Text(
                                    "${bookedBookings.length}",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                    "Upcoming",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // TABS
                      Container(
                        margin: EdgeInsets.all(16),
                        padding: EdgeInsets.all(4),

                        decoration: BoxDecoration(
                          color: Color(0xFF141414),
                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTab = 0;
                                  });
                                },

                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 14),

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),

                                    gradient: selectedTab == 0
                                        ? LinearGradient(
                                            colors: [
                                              AppTheme.cyan,
                                              AppTheme.purple,
                                            ],
                                          )
                                        : null,

                                    color: selectedTab == 0
                                        ? null
                                        : Colors.transparent,
                                  ),

                                  child: Center(
                                    child: Text(
                                      "Booked",
                                      style: GoogleFonts.poppins(
                                        color: selectedTab == 0
                                            ? Colors.black
                                            : Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedTab = 1;
                                  });
                                },

                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 14),

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),

                                    gradient: selectedTab == 1
                                        ? LinearGradient(
                                            colors: [
                                              AppTheme.cyan,
                                              AppTheme.purple,
                                            ],
                                          )
                                        : null,

                                    color: selectedTab == 1
                                        ? null
                                        : Colors.transparent,
                                  ),

                                  child: Center(
                                    child: Text(
                                      "Active",
                                      style: GoogleFonts.poppins(
                                        color: selectedTab == 1
                                            ? Colors.black
                                            : Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // LIST
                      Expanded(
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 6,
                              ),

                              child: Align(
                                alignment: Alignment.centerLeft,

                                child: Text(
                                  selectedTab == 0
                                      ? "UPCOMING BOOKINGS"
                                      : "ACTIVE BOOKINGS",

                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ),

                            Expanded(
                              child: currentList.isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            selectedTab == 0
                                                ? Icons.event_available
                                                : Icons.local_parking,
                                            size: 70,
                                            color: AppTheme.cyan.withOpacity(
                                              .7,
                                            ),
                                          ),

                                          SizedBox(height: 16),

                                          Text(
                                            selectedTab == 0
                                                ? "No Upcoming Bookings"
                                                : "No Active Bookings",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          SizedBox(height: 8),

                                          Text(
                                            selectedTab == 0
                                                ? "Your upcoming reservations will appear here"
                                                : "Your active parking sessions will appear here",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount: currentList.length,

                                      itemBuilder: (context, index) {
                                        var b = currentList[index];

                                        return buildBookingCard(b);
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
    );
  }
}
