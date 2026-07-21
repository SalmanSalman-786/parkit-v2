import 'package:flutter/material.dart';
import 'package:parking_app/screens/history_screen.dart';
import 'package:parking_app/screens/my_bookings_screen.dart';
import 'package:parking_app/screens/parking_explorer_screen.dart';
import 'package:parking_app/screens/profile_screen.dart';
import 'package:parking_app/theme/app_theme.dart';
import 'package:parking_app/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'package:geolocator/geolocator.dart';
import '../services/place_service.dart';
import 'parking_detail_screen.dart';
import 'notification_screen.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geocoding/geocoding.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final ScrollController scrollController = ScrollController();

  final GlobalKey nearbySectionKey = GlobalKey();

  bool isCurrentLocationSearch = false;

  List parkings = [];
  List allParkings = [];
  List suggestions = [];
  String userName = "";

  bool isLoading = false;
  bool isPlaceSelected = false;
  bool isAdmin = false;

  int currentIndex = 0;

  Map? nearestParking;
  bool showParkingMessage = false;
  String parkingMessage = "";

  double? userLat;
  double? userLng;

  double? referenceLat;
  double? referenceLng;

  int unreadCount = 0;

  bool isFindingNearby = false;
  bool locationAvailable = false;

  final Color primaryColor = AppTheme.cyan;

  final CarouselSliderController carouselController =
      CarouselSliderController();

  TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  String locationTitle = "Tap Find Nearby";
  String locationSubtitle = "to detect location";

  Future<void> loadUnreadCount() async {
    try {
      final count = await ApiService.getUnreadCount();

      if (!mounted) return;

      setState(() {
        unreadCount = count;
      });
    } catch (_) {}
  }

  String getImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return "";
    }

    // Cloudinary image
    if (imageUrl.startsWith("http")) {
      return imageUrl;
    }

    // Old local upload
    return "${ApiService.serverUrl}$imageUrl";
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    loadUnreadCount();
    loadData();
    checkRole();
    loadUserName();

    loadCurrentLocation();
  }

  Future<void> loadCurrentLocation() async {
    try {
      Position? position = await getCurrentLocation();

      if (!mounted) return;

      // Check first
      if (position == null) {
        setState(() {
          locationAvailable = false;
          locationTitle = "Location Disabled";
          locationSubtitle = "Enable location to discover nearby parking";
        });
        return;
      }

      userLat = position.latitude;
      userLng = position.longitude;
      locationAvailable = true;

      referenceLat = userLat;
      referenceLng = userLng;

      isCurrentLocationSearch = true;

      // Load nearby parking automatically
      await loadNearby(scroll: false, fillSearchBar: false);

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        setState(() {
          locationTitle =
              place.locality ??
              place.subAdministrativeArea ??
              "Current Location";

          locationSubtitle = place.administrativeArea ?? "";

          isCurrentLocationSearch = true;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        locationAvailable = false;
        locationTitle = "Location";
        locationSubtitle = "Unavailable";
      });
    }
  }

  // 🔐 ROLE CHECK
  void checkRole() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    String? role = prefs.getString("role");

    setState(() {
      isAdmin = role?.contains("ADMIN") ?? false;
    });
  }

  void loadUserName() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      userName = prefs.getString("name") ?? "User";
    });
  }

  // 🔥 LOAD ALL PARKINGS
  void loadData() async {
    if (isLoading) return;
    try {
      setState(() => isLoading = true);

      var data = await ApiService.getParkings();

      if (!mounted) return;

      setState(() {
        allParkings = List.from(data);

        parkings = List.from(data);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      showMessage("Failed to load parkings");
    }
  }

  // 📍 LOCATION
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      setState(() {
        locationAvailable = false;
        locationTitle = "Location Disabled";
        locationSubtitle = "Enable location to discover nearby parking";
      });

      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        locationAvailable = false;
        locationTitle = "Location Disabled";
        locationSubtitle = "Enable location to discover nearby parking";
      });

      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<void> openNavigation(double lat, double lng) async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      showMessage("Could not open navigation");
    }
  }

  String getDistance(dynamic parking) {
    if (userLat == null || userLng == null) {
      return "-- km";
    }

    double distance = Geolocator.distanceBetween(
      referenceLat!,
      referenceLng!,
      parking['latitude'],
      parking['longitude'],
    );

    if (isCurrentLocationSearch) {
      return "${(distance / 1000).toStringAsFixed(1)} km from your location";
    } else {
      return "${(distance / 1000).toStringAsFixed(1)} km from destination";
    }
  }

  // 📍 NEARBY
  Future<void> loadNearby({
    bool scroll = true,
    bool fillSearchBar = false,
  }) async {
    if (isFindingNearby) return;
    try {
      setState(() {
        isFindingNearby = true;
      });
      var position = await getCurrentLocation();

      if (position == null) {
        setState(() {
          isFindingNearby = false;
        });

        showMessage("Location permission required");
        return;
      }

      userLat = position.latitude;
      userLng = position.longitude;

      referenceLat = userLat;
      referenceLng = userLng;

      isCurrentLocationSearch = true;

      // Reverse geocoding (optional)
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;

          if (mounted) {
            setState(() {
              locationTitle =
                  place.locality ??
                  place.subAdministrativeArea ??
                  "Current Location";

              locationSubtitle = place.administrativeArea ?? "";

              isCurrentLocationSearch = true;

              if (fillSearchBar) {
                searchController.text = locationTitle;
              }
            });
          }
        }
      } catch (e) {
        AppLogger.debug("Reverse geocoding failed: $e");

        if (mounted) {
          setState(() {
            locationTitle = "Current Location";
            locationSubtitle = "";
          });
        }
      }

      if (mounted) {
        setState(() => isLoading = true);
      }

      var response = await ApiService.getNearby(
        position.latitude,
        position.longitude,
      );
      if (!mounted) return;

      var data = response["parkings"];

      if (mounted) {
        setState(() {
          parkings = data;

          parkings.sort((a, b) {
            double d1 = Geolocator.distanceBetween(
              userLat!,
              userLng!,
              a['latitude'],
              a['longitude'],
            );

            double d2 = Geolocator.distanceBetween(
              userLat!,
              userLng!,
              b['latitude'],
              b['longitude'],
            );

            return d1.compareTo(d2);
          });

          suggestions = [];
          isLoading = false;
          isFindingNearby = false;
        });

        // 👇 ADD THIS HERE
        if (response["fallback"] == true) {
          setState(() {
            parkingMessage = response["message"];
            showParkingMessage = true;
            nearestParking = parkings.isNotEmpty ? parkings.first : null;
          });
        }

        if (scroll) {
          await scrollToNearby();
        }
      }
    } catch (e) {
      AppLogger.debug("Nearby Error: $e");

      if (mounted) {
        setState(() {
          isLoading = false;
          isFindingNearby = false;
        });
      }

      showMessage("Failed to load nearby parking");
    }
  }

  // 🔍 SEARCH
  void fetchSuggestions(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (value.isEmpty) {
      setState(() {
        suggestions = [];
        parkings = allParkings;
        isLoading = false;
        isPlaceSelected = false;
      });
      return;
    }

    setState(() {
      showParkingMessage = false;
    });

    setState(() => isPlaceSelected = false);

    _debounce = Timer(Duration(milliseconds: 500), () async {
      if (value.length < 3) {
        setState(() => suggestions = []);
        return;
      }

      try {
        setState(() => isLoading = true);

        var data = await PlaceService.getSuggestions(value);
        if (!mounted) return;

        setState(() {
          suggestions = data;
          isLoading = false;
        });
      } catch (e) {
        setState(() => isLoading = false);
      }
    });
  }

  // 📍 SELECT PLACE
  void selectPlace(dynamic s) async {
    try {
      setState(() {
        searchController.text = s["name"] ?? s["display_name"].split(",").first;
        isPlaceSelected = true;
      });

      var location = await PlaceService.getLatLng(s);

      if (!mounted) return;

      if (location == null) return;

      referenceLat = location['lat'];
      referenceLng = location['lng'];

      isCurrentLocationSearch = false;

      setState(() => isLoading = true);

      var response = await ApiService.getNearby(
        location['lat']!,
        location['lng']!,
      );
      if (!mounted) return;

      var data = response["parkings"];

      setState(() {
        parkings = data;

        parkings.sort((a, b) {
          double d1 = Geolocator.distanceBetween(
            location['lat']!,
            location['lng']!,
            a['latitude'],
            a['longitude'],
          );

          double d2 = Geolocator.distanceBetween(
            location['lat']!,
            location['lng']!,
            b['latitude'],
            b['longitude'],
          );

          return d1.compareTo(d2);
        });

        suggestions = [];
        isLoading = false;
      });

      if (parkings.isNotEmpty) {
        setState(() {
          nearestParking = parkings.first;

          parkingMessage = response["fallback"] == true
              ? response["message"]
              : "Nearby parking found: ${parkings.first['name']}";

          showParkingMessage = true;
        });
      } else {
        setState(() {
          nearestParking = null;
          parkingMessage = "No parking available.";
          showParkingMessage = true;
        });
      }

      await scrollToNearby();
    } catch (e) {
      setState(() => isLoading = false);
      showMessage("Failed to load location");
    }
  }

  Future<void> scrollToNearby() async {
    await Future.delayed(const Duration(milliseconds: 100));

    final context = nearbySectionKey.currentContext;

    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        alignment: .05,
      );
    }
  }

  // 🔔 MESSAGE
  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    scrollController.dispose();
    searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      await loadCurrentLocation();
      await loadUnreadCount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      bottomNavigationBar: Container(
        margin: EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          border: Border.all(color: Colors.white.withOpacity(.05)),
          boxShadow: [
            BoxShadow(color: AppTheme.cyan.withOpacity(.08), blurRadius: 20),
          ],
          borderRadius: BorderRadius.circular(25),
        ),

        child: Theme(
          data: Theme.of(context).copyWith(canvasColor: Colors.transparent),

          child: BottomNavigationBar(
            backgroundColor: Colors.transparent,
            elevation: 0,

            currentIndex: currentIndex,

            selectedItemColor: primaryColor,
            unselectedItemColor: Colors.grey,

            type: BottomNavigationBarType.fixed,

            showUnselectedLabels: true,

            selectedLabelStyle: TextStyle(fontSize: 12),

            unselectedLabelStyle: TextStyle(fontSize: 12),

            onTap: (index) {
              setState(() {
                currentIndex = index;
              });

              if (index == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MyBookingsScreen()),
                );
              }

              if (index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HistoryScreen()),
                );
              }

              if (index == 3) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileScreen()),
                );
              }
            },

            items: [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),

              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long),
                label: "Bookings",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: "History",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),

      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                /// TOP SECTION
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      /// GREETING
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hi,",
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userName,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),

                      /// NOTIFICATION
                      GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationScreen(),
                            ),
                          );

                          loadUnreadCount();
                        },
                        child: Container(
                          height: 56,
                          width: 56,

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),

                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.cyan.withOpacity(.25),
                                AppTheme.purple.withOpacity(.18),
                              ],
                            ),

                            border: Border.all(
                              color: Colors.white.withOpacity(.06),
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.cyan.withOpacity(.18),
                                blurRadius: 20,
                              ),
                            ],
                          ),

                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Center(
                                child: Icon(
                                  Icons.notifications_none,
                                  color: Colors.white,
                                ),
                              ),

                              if (unreadCount > 0)
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),

                                    constraints: const BoxConstraints(
                                      minWidth: 18,
                                      minHeight: 18,
                                    ),

                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),

                                    child: Text(
                                      unreadCount > 99
                                          ? "99+"
                                          : unreadCount.toString(),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// SEARCH BAR
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),

                  child: Column(
                    children: [
                      /// SEARCH FIELD
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),

                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.cyan.withOpacity(.08),
                              blurRadius: 20,
                            ),
                          ],
                        ),

                        child: TextField(
                          controller: searchController,
                          style: TextStyle(color: Colors.white),

                          decoration: InputDecoration(
                            hintText: "Search nearest destination...",
                            hintStyle: TextStyle(color: Colors.grey),

                            prefixIcon: Icon(Icons.search, color: primaryColor),

                            suffixIcon: searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close),

                                    onPressed: () {
                                      searchController.clear();

                                      setState(() {
                                        suggestions = [];

                                        // Restore default reference to current location
                                        referenceLat = userLat;
                                        referenceLng = userLng;

                                        isCurrentLocationSearch = true;

                                        isPlaceSelected = false;

                                        showParkingMessage = false;

                                        nearestParking = null;
                                        parkingMessage = "";
                                      });
                                      loadNearby(
                                        scroll: false,
                                        fillSearchBar: false,
                                      );
                                    },
                                  )
                                : null,

                            filled: true,
                            fillColor: const Color(0xFF111827),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(.05),
                              ),
                            ),

                            contentPadding: EdgeInsets.symmetric(vertical: 18),

                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(
                                color: primaryColor,
                                width: 1.2,
                              ),
                            ),

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),

                          onChanged: (value) {
                            fetchSuggestions(value);
                            setState(() {});
                          },
                        ),
                      ),

                      /// SEARCH SUGGESTIONS
                      if (suggestions.isNotEmpty)
                        Container(
                          margin: EdgeInsets.only(top: 10),
                          padding: EdgeInsets.all(10),

                          decoration: BoxDecoration(
                            color: Color(0xFF141414),
                            borderRadius: BorderRadius.circular(20),

                            border: Border.all(color: Colors.white10),
                          ),

                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),

                            itemCount: suggestions.length,

                            itemBuilder: (context, index) {
                              var s = suggestions[index];

                              return ListTile(
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),

                                leading: Container(
                                  padding: EdgeInsets.all(8),

                                  decoration: BoxDecoration(
                                    color: primaryColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),

                                  child: Icon(
                                    Icons.location_on,
                                    color: primaryColor,
                                    size: 20,
                                  ),
                                ),

                                title: Text(
                                  s['display_name'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,

                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),

                                onTap: () => selectPlace(s),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),

                if (showParkingMessage)
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    padding: EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: Color(0xFF141414),
                      borderRadius: BorderRadius.circular(24),

                      border: Border.all(color: primaryColor, width: 1.5),

                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.2),
                          blurRadius: 20,
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        /// TOP ROW
                        Row(
                          children: [
                            Icon(
                              nearestParking != null
                                  ? Icons.local_parking
                                  : Icons.info_outline,
                              color: primaryColor,
                            ),

                            SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                nearestParking != null
                                    ? "Nearby Parking Found"
                                    : "No Nearby Parking",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  showParkingMessage = false;
                                });
                              },

                              child: Icon(Icons.close, color: Colors.white70),
                            ),
                          ],
                        ),

                        SizedBox(height: 12),

                        if (nearestParking != null) ...[
                          Text(
                            parkingMessage,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ParkingDetailScreen(
                                      parking: nearestParking!,
                                    ),
                                  ),
                                );
                              },
                              icon: Icon(Icons.local_parking),
                              label: Text(
                                "View nearby Parking",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          Text(
                            "No parking available near this destination.",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                /// HERO IMAGE
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),

                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF030B1E),
                        Color(0xFF071633),
                        Color(0xFF0B1F4D),
                        Color(0xFF102C7A),
                        Color(0xFFA020F0),
                      ],
                      stops: [0.0, 0.45, 0.72, 0.88, 1.0],
                    ),

                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppTheme.purple.withOpacity(.35),
                      width: 1.2,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.cyan.withOpacity(.18),
                        blurRadius: 25,
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.my_location, color: Colors.white),
                          ),

                          const SizedBox(width: 12),

                          Text(
                            "CURRENT LOCATION",
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              letterSpacing: 1.5,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  locationTitle,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Text(
                                  locationSubtitle,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Expanded(
                            flex: 3,

                            child: Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: Transform.scale(
                                scale: 2.4,
                                child: Opacity(
                                  opacity: .92,
                                  child: Image.asset(
                                    "assets/images/location_glow.png",
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        width: 250,
                        height: 52,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Color(0xFF00C6FF), Color(0xFF7B2DFF)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF00C6FF),
                                blurRadius: 20,
                                spreadRadius: -5,
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () async {
                                if (!locationAvailable) {
                                  await Geolocator.openLocationSettings();
                                  return;
                                }

                                loadNearby(scroll: true, fillSearchBar: true);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                child: isFindingNearby
                                    ? Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            "Finding nearby...",
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          const Icon(
                                            Icons.navigation_outlined,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              locationAvailable
                                                  ? "Find Nearby Parking"
                                                  : "Enable Location",
                                              style: GoogleFonts.poppins(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_forward,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Quick Actions",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: Row(
                    children: [
                      Expanded(
                        child: buildActionCard(
                          icon: Icons.local_parking,
                          title: "Parking",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ParkingExplorerScreen(),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: buildActionCard(
                          icon: Icons.receipt_long,
                          title: "Bookings",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MyBookingsScreen(),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: buildActionCard(
                          icon: Icons.history,
                          title: "History",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HistoryScreen(),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: buildActionCard(
                          icon: Icons.person,
                          title: "Profile",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProfileScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                /// PARKING TITLE
                Padding(
                  key: nearbySectionKey,
                  padding: EdgeInsets.symmetric(horizontal: 20),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Nearby Parking",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ParkingExplorerScreen(),
                            ),
                          );
                        },
                        child: Text(
                          "View All",
                          style: GoogleFonts.poppins(
                            color: AppTheme.cyan,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15),

                /// PARKING CARDS
                SizedBox(
                  child: parkings.isEmpty
                      ? Center(
                          child: Text(
                            "No parking found",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: parkings.length > 5 ? 5 : parkings.length,
                          itemBuilder: (context, index) {
                            return buildCompactParkingCard(parkings[index]);
                          },
                        ),
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCompactParkingCard(dynamic p) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ParkingDetailScreen(parking: p)),
        );
      },

      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),

        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: const Color(0xFF111827),

          borderRadius: BorderRadius.circular(20),

          border: Border.all(color: Colors.white.withOpacity(.05)),

          boxShadow: [
            BoxShadow(color: AppTheme.cyan.withOpacity(.08), blurRadius: 20),
          ],
        ),

        child: Row(
          children: [
            /// IMAGE
            ClipRRect(
              borderRadius: BorderRadius.circular(16),

              child: Image.network(
                getImageUrl(p['imageUrl']),
                width: 95,
                height: 95,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    color: Colors.grey.shade800,
                    child: const Center(
                      child: Icon(
                        Icons.local_parking,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(width: 12),

            /// DETAILS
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
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "${getDistance(p)} away",
                    style: GoogleFonts.poppins(
                      color: AppTheme.cyan,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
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

            /// NAVIGATION BUTTON
            GestureDetector(
              onTap: () {
                openNavigation(p['latitude'], p['longitude']);
              },

              child: Container(
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  gradient: LinearGradient(
                    colors: [AppTheme.cyan, AppTheme.purple],
                  ),
                ),

                child: const Icon(
                  Icons.navigation,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        height: 78,

        decoration: BoxDecoration(
          color: const Color(0xFF111827),

          borderRadius: BorderRadius.circular(24),

          border: Border.all(color: Colors.white.withOpacity(.05)),

          boxShadow: [
            BoxShadow(color: AppTheme.cyan.withOpacity(.08), blurRadius: 20),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              padding: const EdgeInsets.all(8),

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.cyan.withOpacity(.25),
                    AppTheme.purple.withOpacity(.25),
                  ],
                ),
              ),

              child: Icon(icon, color: Colors.white, size: 22),
            ),

            const SizedBox(height: 8),

            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: AppTheme.cyan.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.cyan),

          const SizedBox(width: 4),

          Text(
            text,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
