import 'package:flutter/material.dart';
import 'package:parking_app/screens/booking_screen.dart';
import 'package:parking_app/screens/multi_day_booking_screen.dart';

class BookingTypeScreen extends StatelessWidget {
  final Map parking;

  const BookingTypeScreen({
    super.key,
    required this.parking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),

      appBar: AppBar(
        backgroundColor: const Color(0xFF050B18),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Choose Booking Type",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              _bookingCard(
                context: context,
                icon: Icons.schedule,
                title: "Hourly Booking",
                subtitle: "Book parking for a few hours",
                gradient: const [
                  Color(0xFF111827),
                  Color(0xFF16213E),
                ],
                iconColor: const Color(0xFF56CCF2),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingScreen(parking: parking),
                    ),
                  );

                  Navigator.pop(context);
                },
              ),

              const SizedBox(height: 18),

              _bookingCard(
                context: context,
                icon: Icons.calendar_month,
                title: "Multi-Day Booking",
                subtitle: "Book parking for one or more days",
                gradient: const [
                  Color(0xFF1F2A66),
                  Color(0xFF5B3DF5),
                ],
                iconColor: Colors.white,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MultiDayBookingScreen(parking: parking),
                    ),
                  );

                  Navigator.pop(context);
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bookingCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Ink(
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          border: Border.all(
            color: Colors.white.withOpacity(.06),
          ),
          boxShadow: [
            BoxShadow(
              color: gradient.last.withOpacity(.20),
              blurRadius: 18,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(.10),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 30,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),

              const Spacer(),

              Align(
                alignment: Alignment.bottomRight,
                child: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white70,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}