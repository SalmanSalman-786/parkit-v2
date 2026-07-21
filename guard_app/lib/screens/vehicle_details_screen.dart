import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class VehicleDetailsScreen extends StatelessWidget {
  final Map vehicle;
  final bool isWalkIn;

  const VehicleDetailsScreen({
    super.key,
    required this.vehicle,
    this.isWalkIn = false,
  });

  String formatDateTime(dynamic value) {
    if (value == null) return "-";

    try {
      final dt = DateTime.parse(value.toString());

      return DateFormat('dd MMM yyyy • hh:mm a').format(dt);
    } catch (e) {
      return value.toString();
    }
  }

  Widget buildDetailTile(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: const Color(0xFF3F51F5).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: const Color(0xFF3F51F5)),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),

                const SizedBox(height: 6),

                Text(
                  value.isEmpty ? "-" : value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3142),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool bookedNotEntered = vehicle["status"] == "BOOKED";
    final bool walkIn = isWalkIn;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF3F51F5)),
        title: const Text(
          "Vehicle Details",
          style: TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3F51F5), Color(0xFF00BCD4)],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, 5),
                  ),
                ],
              ),

              child: Column(
                children: [
                  const Icon(
                    Icons.directions_car,
                    color: Colors.white,
                    size: 60,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    vehicle["vehicleNumber"] ?? "-",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(30),
                    ),

                    child: Text(
                      vehicle["type"] ?? "-",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.phone, color: Colors.white, size: 18),

                      const SizedBox(width: 8),

                      Text(
                        vehicle["phone"] ?? vehicle["phoneNumber"] ?? "-",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            const SizedBox(height: 24),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Vehicle Information",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),

            const SizedBox(height: 18),

            buildDetailTile(
              "Phone Number",
              vehicle["phone"] ?? vehicle["phoneNumber"] ?? "-",
              Icons.phone,
            ),

            if (!isWalkIn)
              buildDetailTile("Source", vehicle["type"] ?? "-", Icons.category),

            buildDetailTile(
              "Vehicle Type",
              vehicle["vehicleType"] ?? "-",
              Icons.directions_car,
            ),

            buildDetailTile(
              bookedNotEntered ? "Expected Entry" : "Entry Time",
              formatDateTime(
                bookedNotEntered ? vehicle["startTime"] : vehicle["entryTime"],
              ),
              Icons.login,
            ),

            if (!walkIn)
              buildDetailTile(
                "Expected Exit",
                formatDateTime(
                  vehicle["expectedExitTime"] ?? vehicle["endTime"],
                ),
                Icons.schedule,
              ),

            if (!isWalkIn)
              buildDetailTile(
                "Fine Amount",
                "₹${vehicle["fineAmount"] ?? 0}",
                Icons.currency_rupee,
              ),

            buildDetailTile(
              "Parking",
              vehicle["parkingName"] ?? "-",
              Icons.local_parking,
            ),
          ],
        ),
      ),
    );
  }
}
