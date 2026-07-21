import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:parking_app/screens/my_bookings_screen.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parking_app/theme/app_theme.dart';
import 'package:parking_app/utils/app_logger.dart';


class BookingSuccessScreen extends StatefulWidget {
  final Map booking;
  final bool isMultiDay;

  const BookingSuccessScreen({
    super.key,
    required this.booking,
    this.isMultiDay = false,
  });

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen> {
  late ConfettiController _controller;

  final formatter = DateFormat("d MMM, h:mm a");

  @override
  void initState() {
    super.initState();

    AppLogger.debug("BookingSuccessScreen initialized");

    _controller = ConfettiController(duration: const Duration(seconds: 4));

    _controller.play();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String formatDate(String? dateStr) {
    try {
      if (dateStr == null) return "-";

      return formatter.format(DateTime.parse(dateStr));
    } catch (e) {
      return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingId = widget.booking['bookingId']?.toString() ?? "";
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF050B18),
        elevation: 0,

        automaticallyImplyLeading: false,

        title: Text(
          "Success",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
      ),

      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ✅ SUCCESS ICON
                    const SizedBox(height: 25),

                    // 📄 DETAILS CARD
                    Column(
                      children: [
                        Container(
                          width: 110,
                          height: 110,

                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.purple.withOpacity(.35),
                                blurRadius: 35,
                                spreadRadius: 3,
                              ),
                            ],
                            shape: BoxShape.circle,

                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,

                              colors: [AppTheme.cyan, AppTheme.purple],
                            ),
                          ),

                          child: Icon(
                            Icons.check_rounded,
                            color: Colors.black,
                            size: 80,
                          ),
                        ),

                        SizedBox(height: 24),

                        Text(
                          widget.isMultiDay
                              ? "MULTI-DAY BOOKING CONFIRMED"
                              : "BOOKING CONFIRMED",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            letterSpacing: 1.2,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          widget.isMultiDay
                              ? "Your parking has been reserved for multiple days."
                              : "Your parking slot has been reserved successfully.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 10),

                        Container(
                          margin: EdgeInsets.only(top: 8),

                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),

                          decoration: BoxDecoration(
                            color: AppTheme.cyan.withOpacity(.10),
                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: Text(
                            "Ref #${bookingId.length > 8 ? bookingId.substring(0, 8) : bookingId}",
                            style: GoogleFonts.poppins(
                              color: AppTheme.cyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: widget.isMultiDay
                                ? AppTheme.purple.withOpacity(.15)
                                : AppTheme.cyan.withOpacity(.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: widget.isMultiDay
                                  ? AppTheme.purple.withOpacity(.35)
                                  : AppTheme.cyan.withOpacity(.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.isMultiDay
                                    ? Icons.date_range
                                    : Icons.schedule,
                                size: 18,
                                color: widget.isMultiDay
                                    ? AppTheme.purple
                                    : AppTheme.cyan,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.isMultiDay
                                    ? "MULTI-DAY BOOKING"
                                    : "HOURLY BOOKING",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    Container(
                      margin: EdgeInsets.only(top: 30),
                      padding: EdgeInsets.all(24),

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),

                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,

                          colors: [Color(0xFF071325), Color(0xFF0B1A33)],
                        ),

                        border: Border.all(
                          color: AppTheme.cyan.withOpacity(.08),
                        ),
                      ),

                      child: Column(
                        children: [
                          Text(
                            widget.booking['parkingName'] ?? "Parking",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                            ),
                          ),

                          SizedBox(height: 10),

                          Text(
                            widget.booking['vehicleNumber'] ?? "-",
                            style: GoogleFonts.poppins(
                              color: AppTheme.cyan,
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                            ),
                          ),

                          SizedBox(height: 6),

                          Text(
                            widget.booking['location'] ?? "-",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),

                          Divider(color: Colors.white12, height: 40),

                          // Text(
                          //   formatDate(widget.booking['startTime']),
                          //   style: GoogleFonts.poppins(color: Colors.white),
                          // ),
                          SizedBox(height: 10),

                          Text(
                            "TOTAL PAID",
                            style: GoogleFonts.poppins(
                              color: Colors.white38,
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          Text(
                            "₹${widget.booking['amount']}",
                            style: GoogleFonts.poppins(
                              color: AppTheme.cyan,
                              fontWeight: FontWeight.w800,
                              fontSize: 34,
                            ),
                          ),

                          SizedBox(height: 12),

                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.cyan.withOpacity(.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "Slot Reserved Successfully",
                              style: GoogleFonts.poppins(
                                color: AppTheme.cyan,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.05),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: widget.isMultiDay
                          ? Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Start Date",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      formatDate(widget.booking["startTime"]),
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "End Date",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      formatDate(widget.booking["endTime"]),
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),

                                const Divider(color: Colors.white24),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Duration",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Builder(
                                      builder: (_) {
                                        try {
                                          final start = DateTime.parse(
                                            widget.booking["startTime"],
                                          );
                                          final end = DateTime.parse(
                                            widget.booking["endTime"],
                                          );

                                          final startDate = DateTime(
                                            start.year,
                                            start.month,
                                            start.day,
                                          );

                                          final endDate = DateTime(
                                            end.year,
                                            end.month,
                                            end.day,
                                          );

                                          final days =
                                              endDate
                                                  .difference(startDate)
                                                  .inDays +
                                              1;

                                          return Text(
                                            "$days Day${days > 1 ? "s" : ""}",
                                            style: GoogleFonts.poppins(
                                              color: AppTheme.cyan,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          );
                                        } catch (_) {
                                          return Text(
                                            "-",
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Start Time",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      formatDate(widget.booking["startTime"]),
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "End Time",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      formatDate(widget.booking["endTime"]),
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),

                    SizedBox(height: 20),
                    // 🚀 BUTTONS
                    Container(
                      height: 56,

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),

                        gradient: LinearGradient(
                          colors: [AppTheme.cyan, AppTheme.purple],
                        ),
                      ),

                      child: ElevatedButton.icon(
                        icon: Icon(Icons.local_parking_rounded),

                        label: Text(
                          "View My Booking",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),

                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MyBookingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Align(
              alignment: Alignment.topCenter,

              child: ConfettiWidget(
                confettiController: _controller,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.05,
                numberOfParticles: 20,
                gravity: 0.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
