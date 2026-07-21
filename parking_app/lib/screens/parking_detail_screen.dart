import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:parking_app/screens/booking_type_screen.dart';
import 'package:parking_app/theme/app_theme.dart';
import 'package:parking_app/utils/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';

class ParkingDetailScreen extends StatefulWidget {
  final Map parking;

  const ParkingDetailScreen({super.key, required this.parking});

  @override
  State<ParkingDetailScreen> createState() => _ParkingDetailScreenState();
}

class _ParkingDetailScreenState extends State<ParkingDetailScreen> {
  Map? parkingData;
  bool isLoading = true;
  Map<String, dynamic>? carBreakdown;
  Map<String, dynamic>? bikeBreakdown;

  bool loadingBreakdown = true;
  final Color neonGreen = const Color(0xFF9EFF4F);

  Timer? refreshTimer;

  double? userLat;
  double? userLng;

  @override
  void initState() {
    super.initState();
    parkingData = widget.parking;
    loadParking();
    loadCapacityBreakdown();
    loadCurrentLocation();

    // 🔄 AUTO REFRESH EVERY 5s
    refreshTimer = Timer.periodic(Duration(seconds: 5), (timer) {
      loadParking();
      loadCapacityBreakdown();
    });
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> openNavigation() async {
    final lat = widget.parking["latitude"];
    final lng = widget.parking["longitude"];

    final Uri url = Uri.parse(
      "https://www.google.com/maps/dir/?api=1&destination=$lat,$lng",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  // 🔄 FETCH UPDATED PARKING
  void loadParking() async {
    try {
      var data = await ApiService.getParkings();

      var updated = data.firstWhere(
        (p) => p['id'] == widget.parking['id'],
        orElse: () => widget.parking,
      );

      if (!mounted) return;

      setState(() {
        parkingData = updated;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> loadCapacityBreakdown() async {
    try {
      final car = await ApiService.getCapacityBreakdown(
        parkingId: widget.parking["id"],
        vehicleType: "FOUR_WHEELER",
      );

      final bike = await ApiService.getCapacityBreakdown(
        parkingId: widget.parking["id"],
        vehicleType: "TWO_WHEELER",
      );

      if (!mounted) return;

      setState(() {
        carBreakdown = car;
        bikeBreakdown = bike;
        loadingBreakdown = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingBreakdown = false;
      });
    }
  }

  Future<void> loadCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      setState(() {
        userLat = position.latitude;
        userLng = position.longitude;
      });
    } catch (e) {
      AppLogger.debug("Location error: $e");
    }
  }

  String getDistance() {
    if (userLat == null || userLng == null) {
      return "Calculating...";
    }

    double distance = Geolocator.distanceBetween(
      userLat!,
      userLng!,
      widget.parking["latitude"],
      widget.parking["longitude"],
    );

    return "${(distance / 1000).toStringAsFixed(1)} km away";
  }

  Widget buildFeatureTile(String title, IconData icon) {
    return Container(
      width: 105,
      height: 95,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),

        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1A33), Color(0xFF111827)],
        ),

        border: Border.all(color: Colors.white.withOpacity(.06)),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(icon, color: AppTheme.cyan, size: 28),

          SizedBox(height: 10),

          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = parkingData;

    return Scaffold(
      backgroundColor: const Color(0xFF050B18),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),

        decoration: BoxDecoration(
          color: const Color(0xFF0B1020),

          border: Border(top: BorderSide(color: Colors.white.withOpacity(.05))),
        ),

        child: SafeArea(
          child: Container(
            height: 58,

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),

              gradient: LinearGradient(
                colors: [AppTheme.cyan, AppTheme.purple],
              ),
            ),

            child: Material(
              color: Colors.transparent,

              child: InkWell(
                borderRadius: BorderRadius.circular(18),

                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookingTypeScreen(parking: data!),
                    ),
                  );

                  loadParking();
                },

                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(Icons.local_parking, color: Colors.white),

                    SizedBox(width: 10),

                    Text(
                      "Book Slot",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator(color: neonGreen))
          : data == null
          ? Center(child: Text("Parking not found"))
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// PARKING IMAGE
                    /// PARKING IMAGE
                    Container(
                      height: 340,
                      width: double.infinity,

                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),

                        child: Stack(
                          fit: StackFit.expand,

                          children: [
                            /// IMAGE
                            data['imageUrl'] != null &&
                                    data['imageUrl'].toString().isNotEmpty
                                ? Image.network(
                                    data['imageUrl'].startsWith("http")
                                        ? data['imageUrl']
                                        : "${ApiService.serverUrl}${data['imageUrl']}",
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) {
                                      return Image.asset(
                                        "assets/images/parking_detail.jpg",
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  )
                                : Image.asset(
                                    "assets/images/parking_detail.jpg",
                                    fit: BoxFit.cover,
                                  ),

                            /// DARK OVERLAY
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,

                                  colors: [
                                    Color(0x66050B18),
                                    Color(0xCC081325),
                                  ],
                                ),
                              ),
                            ),

                            /// TEXT OVER IMAGE
                            Positioned(
                              left: 20,
                              bottom: 20,

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),

                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppTheme.cyan.withOpacity(.25),
                                          AppTheme.purple.withOpacity(.18),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(30),

                                      border: Border.all(
                                        color: AppTheme.cyan.withOpacity(.25),
                                      ),
                                    ),

                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified,
                                          color: AppTheme.cyan,
                                          size: 14,
                                        ),

                                        SizedBox(width: 6),

                                        Text(
                                          "VERIFIED PARKING",
                                          style: TextStyle(
                                            color: AppTheme.cyan,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: 10),

                                  SizedBox(
                                    width: 250,
                                    child: Text(
                                      data['name'],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,

                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                  SizedBox(height: 6),

                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        color: Colors.white70,
                                        size: 16,
                                      ),

                                      SizedBox(width: 4),

                                      SizedBox(
                                        width: 220,
                                        child: Text(
                                          data['location'] ?? "",

                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,

                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 15,
                              left: 15,
                              right: 15,

                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,

                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(.35),
                                      shape: BoxShape.circle,
                                    ),

                                    child: IconButton(
                                      onPressed: () => Navigator.pop(context),

                                      icon: const Icon(
                                        Icons.arrow_back,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),

                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppTheme.cyan.withOpacity(.20),
                                          AppTheme.purple.withOpacity(.12),
                                        ],
                                      ),

                                      borderRadius: BorderRadius.circular(20),

                                      border: Border.all(
                                        color: AppTheme.cyan.withOpacity(.25),
                                      ),
                                    ),

                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          color: AppTheme.cyan,
                                          size: 10,
                                        ),

                                        SizedBox(width: 6),

                                        Text(
                                          "OPEN NOW",
                                          style: TextStyle(
                                            color: AppTheme.cyan,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 25),

                    Text(
                      "Secure parking facility with easy access for both cars and bikes. Convenient location with smooth entry and exit.",
                      style: TextStyle(color: Colors.white70, height: 1.5),
                    ),

                    SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),

                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xFF111827), Color(0xFF16213E)],
                        ),

                        border: Border.all(
                          color: Colors.white.withOpacity(.05),
                        ),
                      ),

                      child: Row(
                        children: [
                          Container(
                            height: 50,
                            width: 50,

                            decoration: BoxDecoration(
                              shape: BoxShape.circle,

                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.cyan.withOpacity(.2),
                                  AppTheme.purple.withOpacity(.2),
                                ],
                              ),
                            ),

                            child: Icon(
                              Icons.location_on,
                              color: AppTheme.cyan,
                            ),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  getDistance(),
                                  style: TextStyle(
                                    color: AppTheme.cyan,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(height: 2),

                                Text(
                                  "From your current location",
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          ElevatedButton.icon(
                            onPressed: openNavigation,

                            icon: Icon(Icons.navigation),
                            label: Text("Navigate"),

                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.purple,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 🚗 VEHICLE CARDS
                    SizedBox(height: 20),

                    Text(
                      "Availability Overview",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 15),

                    if (loadingBreakdown)
                      Center(child: CircularProgressIndicator(color: neonGreen))
                    else
                      Column(
                        children: [
                          // WALK-IN STATUS
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,

                                colors: [Color(0xFF071325), Color(0xFF0B1A33)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppTheme.cyan.withOpacity(.12),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.bolt,
                                      color: AppTheme.cyan,
                                      size: 18,
                                    ),

                                    SizedBox(width: 8),

                                    Text(
                                      "WALK-IN AVAILABILITY",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 20),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Container(
                                            height: 52,
                                            width: 52,

                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,

                                              gradient: LinearGradient(
                                                colors: [
                                                  AppTheme.cyan.withOpacity(
                                                    .25,
                                                  ),
                                                  AppTheme.purple.withOpacity(
                                                    .15,
                                                  ),
                                                ],
                                              ),

                                              border: Border.all(
                                                color: AppTheme.cyan
                                                    .withOpacity(.25),
                                              ),
                                            ),

                                            child: Icon(
                                              Icons.directions_car,
                                              color: AppTheme.cyan,
                                              size: 24,
                                            ),
                                          ),

                                          SizedBox(height: 8),

                                          Text(
                                            "Cars Available",
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),

                                          SizedBox(height: 8),

                                          Text(
                                            "${carBreakdown?['activeWalkins'] ?? 0} / ${carBreakdown?['walkinCapacity'] ?? 0}",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 24,
                                            ),
                                          ),

                                          const SizedBox(height: 4),

                                          const Text(
                                            "Cars",
                                            style: TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          SizedBox(height: 6),

                                          SizedBox(height: 8),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 140,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),
                                      color: Colors.white10,
                                    ),

                                    Expanded(
                                      child: Column(
                                        children: [
                                          Container(
                                            height: 52,
                                            width: 52,

                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,

                                              gradient: LinearGradient(
                                                colors: [
                                                  AppTheme.purple.withOpacity(
                                                    .25,
                                                  ),
                                                  AppTheme.cyan.withOpacity(
                                                    .15,
                                                  ),
                                                ],
                                              ),

                                              border: Border.all(
                                                color: AppTheme.purple
                                                    .withOpacity(.25),
                                              ),
                                            ),

                                            child: Icon(
                                              Icons.two_wheeler,
                                              color: AppTheme.purple,
                                              size: 24,
                                            ),
                                          ),

                                          SizedBox(height: 8),

                                          Text(
                                            "Bikes Available",
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),

                                          SizedBox(height: 8),

                                          Text(
                                            "${bikeBreakdown?['activeWalkins'] ?? 0} / ${bikeBreakdown?['walkinCapacity'] ?? 0}",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 24,
                                            ),
                                          ),

                                          const SizedBox(height: 4),

                                          const Text(
                                            "Bikes",
                                            style: TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 15),

                          // BOOKING CAPACITY
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),

                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,

                                colors: [
                                  Color(0xFF141A3A),
                                  Color(0xFF1F2A66),
                                  Color(0xFF5B3DF5),
                                ],
                              ),

                              border: Border.all(
                                color: AppTheme.purple.withOpacity(.25),
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.purple.withOpacity(.3),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_month,
                                      color: Colors.white,
                                      size: 18,
                                    ),

                                    SizedBox(width: 8),

                                    Text(
                                      "BOOKING AVAILABILITY",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 20),

                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Container(
                                            height: 52,
                                            width: 52,

                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,

                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.white.withOpacity(.15),
                                                  AppTheme.purple.withOpacity(
                                                    .20,
                                                  ),
                                                ],
                                              ),

                                              border: Border.all(
                                                color: Colors.white24,
                                              ),
                                            ),

                                            child: Icon(
                                              Icons.directions_car,
                                              color: Colors.white,
                                              size: 24,
                                            ),
                                          ),

                                          SizedBox(height: 8),

                                          Text(
                                            "${carBreakdown?['bookingCount'] ?? 0} / ${carBreakdown?['bookingCapacity'] ?? 0}",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 24,
                                            ),
                                          ),

                                          SizedBox(height: 4),

                                          Text(
                                            "Cars",
                                            style: TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Container(
                                      width: 1,
                                      height: 140,
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),
                                      color: Colors.white24,
                                    ),

                                    Expanded(
                                      child: Column(
                                        children: [
                                          Container(
                                            height: 52,
                                            width: 52,

                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,

                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.white.withOpacity(.15),
                                                  AppTheme.purple.withOpacity(
                                                    .20,
                                                  ),
                                                ],
                                              ),

                                              border: Border.all(
                                                color: Colors.white24,
                                              ),
                                            ),

                                            child: Icon(
                                              Icons.two_wheeler,
                                              color: Colors.white,
                                              size: 24,
                                            ),
                                          ),

                                          SizedBox(height: 8),

                                          Text(
                                            "${bikeBreakdown?['bookingCount'] ?? 0} / ${bikeBreakdown?['bookingCapacity'] ?? 0}",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 24,
                                            ),
                                          ),

                                          SizedBox(height: 4),

                                          Text(
                                            "Bikes",
                                            style: TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                    SizedBox(height: 15),

                    SizedBox(height: 20),

                    // 🔍 VIEW SLOTS BUTTON
                    SizedBox(height: 25),

                    Text(
                      "Parking Features",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Wrap(
                      spacing: 10,
                      runSpacing: 10,

                      children: [
                        buildFeatureTile("Secure", Icons.security),

                        buildFeatureTile("Covered", Icons.roofing),

                        buildFeatureTile("Easy Access", Icons.login),

                        buildFeatureTile("Verified", Icons.verified),

                        buildFeatureTile("Car Parking", Icons.directions_car),

                        buildFeatureTile("Bike Parking", Icons.two_wheeler),
                      ],
                    ),
                    SizedBox(height: 20),

                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
    );
  }
}
