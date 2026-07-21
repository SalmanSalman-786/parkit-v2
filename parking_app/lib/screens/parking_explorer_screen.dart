import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parking_app/utils/app_logger.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'parking_detail_screen.dart';
import 'package:geolocator/geolocator.dart';

class ParkingExplorerScreen extends StatefulWidget {
  const ParkingExplorerScreen({super.key});

  @override
  State<ParkingExplorerScreen> createState() => _ParkingExplorerScreenState();
}

class _ParkingExplorerScreenState extends State<ParkingExplorerScreen> {
  List parkings = [];
  List allParkings = [];
  bool isLoading = true;

  double? userLat;
  double? userLng;

  String selectedFilter = "All";

  int getTotalCars() {
    int total = 0;

    for (var p in parkings) {
      total += ((p['fourWheelerAvailable'] ?? 0) as num).toInt();
    }

    return total;
  }

  int getTotalBikes() {
    int total = 0;

    for (var p in parkings) {
      total += ((p['twoWheelerAvailable'] ?? 0) as num).toInt();
    }

    return total;
  }

  @override
  void initState() {
    super.initState();
    loadParkings();

    loadCurrentLocation();
  }

  Future<void> loadParkings() async {
    try {
      var data = await ApiService.getParkings();

      if (!mounted) return;

      setState(() {
        parkings = data;
        allParkings = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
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
      AppLogger.debug("Failed to get current location: $e");
    }
  }

  String getDistance(dynamic parking) {
    if (userLat == null || userLng == null) {
      return "-- km";
    }

    double distance = Geolocator.distanceBetween(
      userLat!,
      userLng!,
      parking['latitude'],
      parking['longitude'],
    );

    return "${(distance / 1000).toStringAsFixed(1)} km from your location";
  }

  void applyFilter(String filter) {
    setState(() {
      selectedFilter = filter;

      if (filter == "All") {
        parkings = List.from(allParkings);
      } else if (filter == "Nearest") {
        parkings = List.from(allParkings);

        parkings.sort((a, b) {
          double da = Geolocator.distanceBetween(
            userLat ?? 0,
            userLng ?? 0,
            a['latitude'],
            a['longitude'],
          );

          double db = Geolocator.distanceBetween(
            userLat ?? 0,
            userLng ?? 0,
            b['latitude'],
            b['longitude'],
          );

          return da.compareTo(db);
        });
      } else if (filter == "Cars") {
        parkings = List.from(allParkings);

        parkings.sort(
          (a, b) =>
              b['fourWheelerAvailable'].compareTo(a['fourWheelerAvailable']),
        );
      } else if (filter == "Bikes") {
        parkings = List.from(allParkings);

        parkings.sort(
          (a, b) =>
              b['twoWheelerAvailable'].compareTo(a['twoWheelerAvailable']),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),

        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),

                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(width: 8),

                        Text(
                          "Parking Explorer",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Find & Reserve Parking",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      "Across All Locations",
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),

                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF081633),
                      Color(0xFF102C7A),
                      Color(0xFF7B2DFF),
                    ],
                  ),

                  border: Border.all(color: Colors.white.withOpacity(.08)),

                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.cyan.withOpacity(.15),
                      blurRadius: 25,
                    ),
                  ],
                ),

                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 52,
                          width: 52,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            gradient: LinearGradient(
                              colors: [AppTheme.cyan, AppTheme.purple],
                            ),
                          ),

                          child: const Icon(
                            Icons.hub,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                "PARKING NETWORK",
                                style: GoogleFonts.poppins(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                "${parkings.length} Active Locations",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: buildStatBox(
                            "Cars",
                            getTotalCars().toString(),
                            Icons.directions_car,
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: buildStatBox(
                            "Bikes",
                            getTotalBikes().toString(),
                            Icons.two_wheeler,
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: buildStatBox(
                            "Places",
                            "${parkings.length}",
                            Icons.location_on,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),

                child: TextField(
                  style: const TextStyle(color: Colors.white),

                  decoration: InputDecoration(
                    hintText: "Search parking location...",
                    hintStyle: const TextStyle(color: Colors.white54),

                    prefixIcon: Icon(Icons.search, color: AppTheme.cyan),

                    filled: true,
                    fillColor: const Color(0xFF111827),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(.05),
                      ),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppTheme.cyan),
                    ),
                  ),

                  onChanged: (value) {
                    setState(() {
                      if (value.isEmpty) {
                        parkings = List.from(allParkings);
                        return;
                      }

                      parkings = allParkings.where((p) {
                        return p['name'].toString().toLowerCase().contains(
                          value.toLowerCase(),
                        );
                      }).toList();
                    });
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 4,
                ),

                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,

                  child: Row(
                    children: [
                      buildFilterChip("All"),
                      const SizedBox(width: 8),

                      buildFilterChip("Nearest"),
                      const SizedBox(width: 8),

                      buildFilterChip("Cars"),
                      const SizedBox(width: 8),

                      buildFilterChip("Bikes"),
                    ],
                  ),
                ),
              ),

              if (isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                ...parkings.map((p) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: buildParkingTile(p),
                  );
                }),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildParkingTile(dynamic p) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ParkingDetailScreen(parking: p)),
        );
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),

          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF111827), Color(0xFF16213E)],
          ),

          border: Border.all(color: Colors.white12),

          boxShadow: [
            BoxShadow(color: AppTheme.cyan.withOpacity(.08), blurRadius: 15),
          ],
        ),

        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  p['imageUrl'] != null && p['imageUrl'].toString().isNotEmpty
                  ? Image.network(
                      p['imageUrl'].startsWith("http")
                          ? p['imageUrl']
                          : "${ApiService.serverUrl}${p['imageUrl']}",
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: const Color(0xFF111827),
                          ),
                          child: const Icon(
                            Icons.local_parking,
                            color: Colors.white,
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFF111827),
                      ),
                      child: const Icon(
                        Icons.local_parking,
                        color: Colors.white,
                      ),
                    ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    p['name'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),

                  Row(
                    children: [
                      Icon(Icons.location_on, color: AppTheme.cyan, size: 14),

                      const SizedBox(width: 4),

                      Text(
                        getDistance(p),
                        style: GoogleFonts.poppins(
                          color: AppTheme.cyan,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      buildChip(
                        "${p['fourWheelerAvailable']} Cars",
                        Icons.directions_car,
                      ),

                      const SizedBox(width: 6),

                      buildChip(
                        "${p['twoWheelerAvailable']} Bikes",
                        Icons.two_wheeler,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppTheme.cyan, AppTheme.purple],
                ),
              ),

              child: const Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStatBox(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),

      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.08),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.cyan, size: 18),

          const SizedBox(height: 6),

          FittedBox(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 2),

          FittedBox(
            child: Text(
              title,
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFilterChip(String title) {
    bool selected = selectedFilter == title;

    return GestureDetector(
      onTap: () {
        applyFilter(title);
      },

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),

          gradient: selected
              ? LinearGradient(colors: [AppTheme.cyan, AppTheme.purple])
              : null,

          color: selected ? null : const Color(0xFF111827),

          border: Border.all(
            color: selected ? Colors.transparent : Colors.white12,
          ),
        ),

        child: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget buildChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),

      decoration: BoxDecoration(
        color: AppTheme.cyan.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.cyan),

          const SizedBox(width: 4),

          Text(
            text,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
