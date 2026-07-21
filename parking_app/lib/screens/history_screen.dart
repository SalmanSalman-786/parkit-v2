import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parking_app/theme/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List cancelledBookings = [];
  List completedBookings = [];

  int selectedTab = 0;
  bool isLoading = true;

  final formatter = DateFormat("d MMM, h:mm a");

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  // 📄 LOAD HISTORY (SAFE)
  void _loadHistory() async {
    try {
      setState(() => isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      String? userId = prefs.getString("userId");

      if (userId == null) {
        setState(() => isLoading = false);
        return;
      }

      var data = await ApiService.getUserHistory(userId);
      if (!mounted) return;

      setState(() {
        cancelledBookings = data
            .where((b) => b['status'] == "CANCELLED")
            .toList();

        completedBookings = data
            .where((b) => b['status'] == "COMPLETED")
            .toList();

        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _showMessage("Failed to load history");
    }
  }

  // 📅 SAFE DATE FORMAT
  String _formatDate(String? dateStr) {
    try {
      if (dateStr == null) return "-";
      DateTime dt = DateTime.parse(dateStr);
      return formatter.format(dt);
    } catch (e) {
      return "-";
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

  // 🔔 MESSAGE
  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _deleteBooking(String bookingId) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Remove Booking"),
        content: const Text("Remove this booking from your history?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Remove"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.hideBooking(bookingId);

      _showMessage("Booking removed");

      _loadHistory();
    } catch (e) {
      _showMessage("Failed to remove booking");
    }
  }

  Widget _buildHistoryCard(Map<String, dynamic> b) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      padding: EdgeInsets.all(12),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),

        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [Color(0xFF071325), Color(0xFF0B1A33)],
        ),

        border: Border.all(color: AppTheme.cyan.withOpacity(.08)),

        boxShadow: [
          BoxShadow(
            color: AppTheme.cyan.withOpacity(.08),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),

      child: Column(
        children: [
          // HEADER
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

              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: b['status'] == "COMPLETED"
                          ? Colors.green.withOpacity(.15)
                          : Colors.red.withOpacity(.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      b['status'],
                      style: TextStyle(
                        color: b['status'] == "COMPLETED"
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () {
                      _deleteBooking(b["bookingId"]);
                    },
                  ),
                ],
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
                  "${_formatDate(b['startTime'])} → ${_formatDate(b['endTime'])}",
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          Divider(color: Colors.white10),
          if (b['status'] == "COMPLETED")
            Column(
              children: [
                if (b['fineAmount'] != null && b['fineAmount'] > 0)
                  Container(
                    margin: EdgeInsets.only(top: 8),
                    padding: EdgeInsets.all(10),

                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(.12),
                      borderRadius: BorderRadius.circular(12),

                      border: Border.all(color: Colors.orange.withOpacity(.3)),
                    ),

                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange,
                          size: 18,
                        ),

                        SizedBox(width: 8),

                        Text(
                          "Fine: ₹${b['fineAmount']}",
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                if (b['depositRefunded'] == true)
                  Container(
                    margin: EdgeInsets.only(top: 8),
                    padding: EdgeInsets.all(10),

                    decoration: BoxDecoration(
                      color: AppTheme.cyan.withOpacity(.10),
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              color: AppTheme.cyan,
                              size: 18,
                            ),

                            SizedBox(width: 8),

                            Text(
                              "Deposit Refund",
                              style: TextStyle(
                                color: AppTheme.cyan,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 6),

                        Text(
                          "Amount: ₹${b['assuranceDeposit'] ?? 0}",
                          style: TextStyle(color: Colors.white),
                        ),

                        Text(
                          "Status: ${b['depositRefundStatus'] ?? '-'}",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                Container(
                  margin: EdgeInsets.only(top: 8),
                  padding: EdgeInsets.all(10),

                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(.12),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.greenAccent,
                        size: 18,
                      ),

                      SizedBox(width: 8),

                      Text(
                        "Parking Session Completed",
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (b['status'] == "CANCELLED")
            (b['paymentStatus'] == "FAILED")
                // PAYMENT FAILED (user closed Razorpay / payment timeout)
                ? Container(
                    margin: EdgeInsets.only(top: 8),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.withOpacity(.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.redAccent,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Payment Failed",
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 8),

                        Text(
                          "No payment was received.",
                          style: TextStyle(color: Colors.white),
                        ),

                        SizedBox(height: 4),

                        Text(
                          "No refund required.",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  )
                // NORMAL CANCELLED BOOKINGS
                : Container(
                    margin: EdgeInsets.only(top: 8),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.cyan.withOpacity(.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              color: AppTheme.cyan,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Refund Information",
                              style: TextStyle(
                                color: AppTheme.cyan,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 8),

                        if (b['refundStatus'] == "NO_SHOW") ...[
                          Text(
                            "No refund available",
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ] else ...[
                          Text(
                            "Booking Fee Refund: ₹${b['bookingFee'] ?? 0}",
                            style: TextStyle(color: Colors.white),
                          ),

                          Text(
                            "Deposit Refund: ₹${b['assuranceDeposit'] ?? 0}",
                            style: TextStyle(color: Colors.white),
                          ),

                          SizedBox(height: 4),

                          Text(
                            "Total Refund: ₹${(b['bookingFee'] ?? 0) + (b['assuranceDeposit'] ?? 0)}",
                            style: TextStyle(
                              color: AppTheme.cyan,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 4),

                          Text(
                            "Status: ${b['refundStatus'] ?? '-'}",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ],
                    ),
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
          "History",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: AppTheme.cyan),
            onPressed: _loadHistory,
          ),
        ],
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator(color: AppTheme.cyan))
          : cancelledBookings.isEmpty && completedBookings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 60, color: AppTheme.cyan),
                  SizedBox(height: 10),
                  Text(
                    "No history found",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                _loadHistory();
              },

              child: Builder(
                builder: (context) {
                  final currentList = selectedTab == 0
                      ? cancelledBookings
                      : completedBookings;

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
                                  Icon(Icons.check_circle, color: Colors.white),

                                  SizedBox(height: 6),

                                  Text(
                                    "${completedBookings.length}",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                    "Completed",
                                    style: TextStyle(color: Colors.white70),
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
                                  Icon(Icons.cancel, color: Colors.white),

                                  SizedBox(height: 6),

                                  Text(
                                    "${cancelledBookings.length}",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                    "Cancelled",
                                    style: TextStyle(color: Colors.white70),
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
                                              Color(0xFFFF5F56),
                                              Color(0xFFFF3B30),
                                            ],
                                          )
                                        : null,

                                    color: selectedTab == 0
                                        ? null
                                        : Colors.transparent,
                                  ),

                                  child: Center(
                                    child: Text(
                                      "Cancelled",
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
                                      "Completed",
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

                      Expanded(
                        child: ListView.builder(
                          itemCount: currentList.length,

                          itemBuilder: (context, index) {
                            var b = currentList[index];

                            return _buildHistoryCard(b);
                          },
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
