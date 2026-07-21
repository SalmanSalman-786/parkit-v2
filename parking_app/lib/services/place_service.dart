import 'dart:convert';
import 'package:http/http.dart' as http;

class PlaceService {
  // 🔍 Get places from OpenStreetMap
  static Future<List<dynamic>> getSuggestions(String input) async {
    final url =
        "https://nominatim.openstreetmap.org/search?q=$input&format=json&addressdetails=1";

    final res = await http.get(
      Uri.parse(url),
      headers: {
        "User-Agent": "parking-app", // IMPORTANT for OSM
      },
    );

    if (res.statusCode != 200) return [];

    var data = jsonDecode(res.body);

    data = data.where((p) {
      return p['display_name'].toString().toLowerCase().contains('india');
    }).toList();

    return data.take(5).toList();
  }

  // 📍 Extract lat/lng
  static Future<Map<String, double>?> getLatLng(dynamic place) async {
    try {
      return {
        "lat": double.parse(place['lat']),
        "lng": double.parse(place['lon']),
      };
    } catch (e) {
      return null;
    }
  }
}
