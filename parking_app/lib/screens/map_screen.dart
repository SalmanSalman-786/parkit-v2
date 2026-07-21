import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';
import 'booking_screen.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    loadParkings();
  }

  // 🔥 LOAD PARKINGS AND ADD MARKERS
  void loadParkings() async {
    var parkings = await ApiService.getParkings();

    Set<Marker> tempMarkers = {};

    for (var p in parkings) {
      tempMarkers.add(
        Marker(
          markerId: MarkerId(p['id']),
          position: LatLng(p['latitude'], p['longitude']),
          infoWindow: InfoWindow(
            title: p['name'],
            snippet: "Tap for options",
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (_) {
                  return Container(
                    padding: EdgeInsets.all(10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 📍 Parking Name
                        Text(
                          p['name'],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 10),

                        // 🚗 Availability
                        Text(
                          "4W Available: ${p['fourWheelerAvailable']}",
                        ),

                        SizedBox(height: 15),

                        // 🔘 BOOK BUTTON
                        ListTile(
                          leading: Icon(Icons.local_parking),
                          title: Text("Book Parking"),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    BookingScreen(parking: p),
                              ),
                            );
                          },
                        ),

                        // 🔘 NAVIGATE BUTTON
                        ListTile(
                          leading: Icon(Icons.navigation),
                          title: Text("Navigate"),
                          onTap: () {
                            Navigator.pop(context);
                            openNavigation(
                              p['latitude'],
                              p['longitude'],
                            );
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      );
    }

    setState(() {
      markers = tempMarkers;
    });
  }

  // 📍 OPEN GOOGLE MAPS NAVIGATION
  void openNavigation(double lat, double lng) async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open maps")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Nearby Parking"),
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(19.0760, 72.8777), // default location
          zoom: 14,
        ),
        markers: markers,
        myLocationEnabled: true, // 🔥 shows blue dot
        myLocationButtonEnabled: true,
      ),
    );
  }
}