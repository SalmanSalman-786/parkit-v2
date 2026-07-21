import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_page_response.dart';
import '../models/announcement_model.dart';
import '../utils/app_logger.dart';
import 'secure_storage_service.dart';
import 'dart:async';

class ApiService {
  // ⚠️ CHANGE THIS FOR REAL DEVICE / PRODUCTION
  //static const String baseUrl = "http://localhost:8080/api";
  //static const String baseUrl = "http://10.0.2.2:8080/api";

  static const String serverUrl = "https://parkit-v1-production.up.railway.app";

  static const String baseUrl = "$serverUrl/api";

  // 🔒 Refresh synchronization

  static Future<bool>? _refreshFuture;

  // 🔐 GET HEADERS WITH TOKEN
  static Future<Map<String, String>> getHeaders() async {
    String? accessToken = await SecureStorageService.getAccessToken();

    return {
      "Content-Type": "application/json",
      if (accessToken != null) "Authorization": "Bearer $accessToken",
    };
  }

  static dynamic handleResponse(http.Response res) {
    AppLogger.debug("STATUS CODE: ${res.statusCode}");

    AppLogger.debug("RESPONSE BODY: ${res.body}");

    if (res.statusCode == 401) {
      throw Exception("Session expired. Please login again.");
    }

    if (res.statusCode >= 400) {
      try {
        final body = jsonDecode(res.body);

        throw Exception(body["message"] ?? body["error"] ?? "Request failed");
      } on FormatException {
        throw Exception(res.body);
      }
    }

    if (res.body.isEmpty) return null;

    try {
      return jsonDecode(res.body);
    } catch (e) {
      return res.body;
    }
  }

  // ⏱️ COMMON TIMEOUT
  static Future<http.Response> safeRequest(
    Future<http.Response> request,
  ) async {
    try {
      return await request.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw Exception("Request timed out");
    }
  }

  // 🔐 LOGIN
  static Future<dynamic> login(
    String phone,
    String name,
    String firebaseToken,
  ) async {
    // login m1
    try {
      final res = await safeRequest(
        http.post(
          Uri.parse("$baseUrl/auth/login"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "phoneNumber": phone,
            "name": name,
            "firebaseToken": firebaseToken,
          }),
        ),
      );

      final data = handleResponse(res);

      final prefs = await SharedPreferences.getInstance();

      // 🔥 SAVE EVERYTHING
      await SecureStorageService.saveAccessToken(data["accessToken"]);
      await SecureStorageService.saveRefreshToken(data["refreshToken"]);

      await prefs.setString("userId", data["userId"]);
      await prefs.setString("role", data["role"]);

      // 🔥 NEW (OPTIONAL BUT IMPORTANT)
      if (data["name"] != null) {
        await prefs.setString("name", data["name"]);
      }

      return data;
    } catch (e) {
      AppLogger.debug("Login error: $e");
      return null;
    }
  }

  static Future<Map<String, dynamic>?> userExists(String phone) async {
    try {
      final res = await safeRequest(
        http.get(Uri.parse("$baseUrl/auth/user-exists?phone=$phone")),
      );

      return handleResponse(res);
    } catch (e) {
      AppLogger.debug("User exists error: $e");
      return null;
    }
  }

  // 🚪 LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    String? refreshToken = await SecureStorageService.getRefreshToken();

    if (refreshToken != null) {
      try {
        await http.post(
          Uri.parse("$baseUrl/auth/logout"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"refreshToken": refreshToken}),
        );
      } catch (e) {
        AppLogger.debug("Logout API failed: $e");
      }
    }

    await SecureStorageService.clearTokens();

    await prefs.remove("userId");
    await prefs.remove("role");
    await prefs.remove("name");
    await prefs.remove("phone");
  }

  static Future<bool> refreshAccessToken() {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }

    _refreshFuture = (() async {
      try {
        final refreshToken = await SecureStorageService.getRefreshToken();
        if (refreshToken == null) {
          return false;
        }

        AppLogger.debug("Refresh started ${DateTime.now()}");

        final response = await http.post(
          Uri.parse("$baseUrl/auth/refresh"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"refreshToken": refreshToken}),
        );

        AppLogger.debug("Refresh status: ${response.statusCode}");

        if (response.statusCode != 200) {
          return false;
        }

        final data = jsonDecode(response.body);

        await SecureStorageService.saveAccessToken(data["accessToken"]);
        await SecureStorageService.saveRefreshToken(data["refreshToken"]);

        AppLogger.debug("Refresh finished ${DateTime.now()}");

        return true;
      } finally {
        _refreshFuture = null;
      }
    })();

    return _refreshFuture!;
  }

  static Future<http.Response> authenticatedRequest(
    Future<http.Response> Function() request,
  ) async {
    http.Response response = await safeRequest(request());

    if (response.statusCode != 401) {
      return response;
    }

    AppLogger.debug("Access token expired. Refreshing...");

    final refreshed = await refreshAccessToken();

    if (!refreshed) {
      final prefs = await SharedPreferences.getInstance();

      await SecureStorageService.clearTokens();

      await prefs.remove("userId");
      await prefs.remove("role");
      await prefs.remove("name");
      await prefs.remove("phone");

      throw Exception("Session expired");
    }

    AppLogger.debug("Token refreshed. Retrying request...");

    return await safeRequest(request());
  }

  // 📍 GET ALL PARKINGS
  static Future<List<dynamic>> getParkings() async {
    // Home m1 + Details m1 + map m1 + explorer m1
    try {
      final res = await authenticatedRequest(
        () async => await http.get(
          Uri.parse("$baseUrl/parking"),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(res) ?? [];
    } catch (e) {
      AppLogger.debug("Get parkings error: $e");
      return [];
    }
  }

  // 📍 NEARBY PARKINGS
  static Future<Map<String, dynamic>> getNearby(double lat, double lng) async {
    try {
      final res = await authenticatedRequest(
        () async => await http.get(
          Uri.parse("$baseUrl/parking/nearby?lat=$lat&lng=$lng"),
          headers: await getHeaders(),
        ),
      );

      final data = handleResponse(res);

      return {
        "parkings": data["parkings"] ?? [],
        "fallback": data["fallback"] ?? false,
        "message": data["message"] ?? "",
      };
    } catch (e) {
      AppLogger.debug("Nearby error: $e");

      return {"parkings": [], "fallback": false, "message": ""};
    }
  }

  static Future<Map<String, dynamic>> bookSlot(Map data) async {
    final res = await authenticatedRequest(
      () async => await http.post(
        Uri.parse("$baseUrl/booking"),
        headers: await getHeaders(),
        body: jsonEncode(data),
      ),
    );

    return await handleResponse(res);
  }

  // 🚪 EXIT BOOKING (🔥 NEW)
  static Future<Map<String, dynamic>?> exitBooking(String bookingId) async {
    try {
      final res = await authenticatedRequest(
        () async => await http.put(
          Uri.parse("$baseUrl/booking/exit/$bookingId"),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(res);
    } catch (e) {
      AppLogger.debug("Exit error: $e");
      return null;
    }
  }

  // 👀 CANCEL PREVIEW
  static Future<Map<String, dynamic>> getCancelPreview(String bookingId) async {
    final res = await authenticatedRequest(
      () async => await http.get(
        Uri.parse("$baseUrl/booking/cancel-preview/$bookingId"),
        headers: await getHeaders(),
      ),
    );

    return handleResponse(res);
  }

  // ❌ CANCEL BOOKING
  static Future<String> cancelBooking(String bookingId) async {
    //my booking m2
    try {
      final res = await authenticatedRequest(
        () async => await http.put(
          Uri.parse("$baseUrl/booking/cancel/$bookingId"),
          headers: await getHeaders(),
        ),
      );

      final data = handleResponse(res);
      return data["message"] ?? "Cancelled";
    } catch (e) {
      return e.toString();
    }
  }

  // 👤 GET USER
  static Future<dynamic> getUser(String userId) async {
    // profile m1
    try {
      final res = await authenticatedRequest(() async {
        return await http.get(
          Uri.parse("$baseUrl/user/$userId"),
          headers: await getHeaders(),
        );
      });
      return handleResponse(res);
    } catch (e) {
      AppLogger.debug("Get user error: $e");
      return null;
    }
  }

  // 🚗 ADD VEHICLE
  static Future<String> addVehicle(String userId, Map data) async {
    // add vehicle m1
    try {
      final res = await authenticatedRequest(
        () async => await http.put(
          Uri.parse("$baseUrl/user/add-vehicle/$userId"),
          headers: await getHeaders(),
          body: jsonEncode(data),
        ),
      );

      handleResponse(res);
      return "Vehicle added";
    } catch (e) {
      return e.toString();
    }
  }

  // 🗑 DELETE VEHICLE
  static Future<String> deleteVehicle(String userId, String vehicleId) async {
    try {
      final res = await authenticatedRequest(
        () async => await http.delete(
          Uri.parse("$baseUrl/user/vehicle/$userId/$vehicleId"),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(res);
    } catch (e) {
      return e.toString().replaceFirst("Exception: ", "");
    }
  }

  // 📄 USER BOOKINGS
  static Future<List<dynamic>> getUserBookings(String userId) async {
    // my booking screen m1
    try {
      final res = await authenticatedRequest(
        () async => await http.get(
          Uri.parse("$baseUrl/booking/user/$userId"),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(res) ?? [];
    } catch (e) {
      AppLogger.debug("Bookings error: $e");
      return [];
    }
  }

  static Future<void> hideBooking(String bookingId) async {
    final response = await authenticatedRequest(
      () async => await http.delete(
        Uri.parse("$baseUrl/booking/$bookingId/hide"),
        headers: await getHeaders(),
      ),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to remove booking");
    }
  }

  // USER HISTORY
  static Future<List<dynamic>> getUserHistory(String userId) async {
    // my history m1
    try {
      final res = await authenticatedRequest(
        () async => await http.get(
          Uri.parse("$baseUrl/booking/user/$userId/history"),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(res) ?? [];
    } catch (e) {
      AppLogger.debug("History error: $e");
      return [];
    }
  }

  // 🔑 GET STORED USER ID
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("userId");
  }

  // 🔑 GET ROLE
  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role");
  }

  static Future<List<dynamic>> getVehicles() async {
    try {
      final res = await authenticatedRequest(
        () async => await http.get(
          Uri.parse("$baseUrl/vehicle"),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(res); // should return List
    } catch (e) {
      return [];
    }
  }

  static Future<dynamic> createOrder(String bookingId) async {
    final res = await authenticatedRequest(
      () async => await http.post(
        Uri.parse("$baseUrl/payment/create-order?bookingId=$bookingId"),
        headers: await getHeaders(),
      ),
    );

    return await handleResponse(res);
  }

  static Future<bool> verifyPayment({
    // booking screen m4
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final res = await authenticatedRequest(
      () async => await http.post(
        Uri.parse(
          "$baseUrl/payment/verify"
          "?razorpay_order_id=$orderId"
          "&razorpay_payment_id=$paymentId"
          "&razorpay_signature=$signature",
        ),
        headers: await getHeaders(),
      ),
    );

    return await handleResponse(res);
  }

  static Future<dynamic> confirmPayment({
    //booking screen m5
    required String bookingId,
    required String paymentId,
    required String orderId,
  }) async {
    final res = await authenticatedRequest(
      () async => await http.post(
        Uri.parse(
          "$baseUrl/booking/confirm-payment"
          "?bookingId=$bookingId"
          "&paymentId=$paymentId"
          "&orderId=$orderId",
        ),
        headers: await getHeaders(),
      ),
    );

    return await handleResponse(res);
  }

  static Future<void> saveFcmToken(String token) async {
    // login m2
    final res = await authenticatedRequest(
      () async => await http.post(
        Uri.parse("$baseUrl/auth/save-fcm-token?token=$token"),
        headers: await getHeaders(),
      ),
    );

    await handleResponse(res);
  }

  static Future<String?> validateBooking(Map<String, dynamic> data) async {
    try {
      final response = await authenticatedRequest(
        () async => await http.post(
          Uri.parse("$baseUrl/booking/validate"),
          headers: await getHeaders(),
          body: jsonEncode(data),
        ),
      );

      if (response.statusCode == 200) {
        return null;
      }

      try {
        final body = jsonDecode(response.body);
        return body["message"] ?? "Booking validation failed";
      } catch (e) {
        return "Booking validation failed";
      }
    } catch (e) {
      return e.toString().replaceFirst("Exception: ", "");
    }
  }

  static Future<Map<String, dynamic>?> getAvailabilityForDate({
    // booking screen m2
    required String parkingId,
    required String vehicleType,
    required DateTime date,
  }) async {
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

    final res = await authenticatedRequest(
      () async => await http.get(
        Uri.parse(
          "$baseUrl/booking/availability"
          "?parkingId=$parkingId"
          "&vehicleType=$vehicleType"
          "&date=$dateStr",
        ),
        headers: await getHeaders(),
      ),
    );

    return Map<String, dynamic>.from(await handleResponse(res));
  }

  static Future<Map<String, dynamic>?> getAvailabilityForRange({
    required String parkingId,
    required String vehicleType,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final response = await authenticatedRequest(
      () async => await http.get(
        Uri.parse(
          "$baseUrl/booking/availability-range"
          "?parkingId=$parkingId"
          "&vehicleType=$vehicleType"
          "&startTime=${Uri.encodeComponent(startTime.toIso8601String())}"
          "&endTime=${Uri.encodeComponent(endTime.toIso8601String())}",
        ),
        headers: await getHeaders(),
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }

  static Future<Map<String, dynamic>?> getCapacityBreakdown({
    // get count of vehicles available
    required String parkingId,
    required String vehicleType,
  }) async {
    try {
      final response = await authenticatedRequest(
        () async => await http.get(
          Uri.parse(
            "$baseUrl/booking/capacity-breakdown"
            "?parkingId=$parkingId"
            "&vehicleType=$vehicleType",
          ),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(response);
    } catch (e) {
      AppLogger.debug("Capacity breakdown error: $e");
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getPricePreview({
    // booking screen m3
    required String parkingId,
    required String vehicleType,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    try {
      final response = await authenticatedRequest(
        () async => await http.get(
          Uri.parse(
            "$baseUrl/booking/price-preview"
            "?parkingId=$parkingId"
            "&vehicleType=$vehicleType"
            "&startTime=${Uri.encodeComponent(startTime.toIso8601String())}"
            "&endTime=${Uri.encodeComponent(endTime.toIso8601String())}",
          ),
          headers: await getHeaders(),
        ),
      );

      return handleResponse(response);
    } catch (e) {
      AppLogger.debug("Price preview error: $e");
      return null;
    }
  }

  static Future<dynamic> joinWaitlist({
    required String parkingId,
    required String vehicleType,
    required DateTime bookingDate,
  }) async {
    try {
      final res = await authenticatedRequest(
        () async => await http.post(
          Uri.parse("$baseUrl/waitlist"),
          headers: await getHeaders(),
          body: jsonEncode({
            "parkingId": parkingId,
            "vehicleType": vehicleType,
            "bookingDate": bookingDate.toIso8601String(),
          }),
        ),
      );

      return handleResponse(res);
    } catch (e) {
      return null;
    }
  }

  static Future<NotificationPageResponse> getNotifications({
    int page = 0,
    int size = 20,
  }) async {
    final res = await authenticatedRequest(
      () async => await http.get(
        Uri.parse("$baseUrl/notifications?page=$page&size=$size"),
        headers: await getHeaders(),
      ),
    );

    final data = handleResponse(res);

    return NotificationPageResponse.fromJson(data);
  }

  static Future<int> getUnreadCount() async {
    final res = await authenticatedRequest(
      () async => await http.get(
        Uri.parse("$baseUrl/notifications/unread-count"),
        headers: await getHeaders(),
      ),
    );

    return int.parse(res.body);
  }

  static Future<void> markNotificationRead(String notificationId) async {
    final res = await authenticatedRequest(
      () async => await http.put(
        Uri.parse("$baseUrl/notifications/$notificationId/read"),
        headers: await getHeaders(),
      ),
    );

    handleResponse(res);
  }

  static Future<void> markAllNotificationsRead() async {
    final res = await authenticatedRequest(
      () async => await http.put(
        Uri.parse("$baseUrl/notifications/read-all"),
        headers: await getHeaders(),
      ),
    );

    handleResponse(res);
  }

  static Future<void> deleteNotification(String notificationId) async {
    final res = await authenticatedRequest(
      () async => await http.delete(
        Uri.parse("$baseUrl/notifications/$notificationId"),
        headers: await getHeaders(),
      ),
    );

    handleResponse(res);
  }

  static Future<void> clearReadNotifications() async {
    final res = await authenticatedRequest(
      () async => await http.delete(
        Uri.parse("$baseUrl/notifications/read"),
        headers: await getHeaders(),
      ),
    );

    handleResponse(res);
  }

  static Future<List<AnnouncementModel>> getAnnouncements() async {
    final response = await authenticatedRequest(
      () async => await http.get(
        Uri.parse("$baseUrl/announcements"),
        headers: await getHeaders(),
      ),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load announcements");
    }

    final List data = jsonDecode(response.body);

    return data.map((e) => AnnouncementModel.fromJson(e)).toList();
  }
}
