import 'package:flutter/material.dart';
import 'package:parking_app/screens/splash_screen.dart';
import 'package:parking_app/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'vehicle_management_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map? user;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String? userId = prefs.getString("userId");

      if (userId == null) return;

      var data = await ApiService.getUser(userId);

      if (!mounted) return;

      setState(() {
        user = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> deleteVehicle(Map vehicle) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Remove Vehicle"),
          content: Text("Remove ${vehicle['vehicleNumber']} ?"),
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
        );
      },
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();

    String userId = prefs.getString("userId")!;

    String message = await ApiService.deleteVehicle(
      userId,
      vehicle["vehicleId"],
    );

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    loadProfile();
  }

  Widget profileTile(IconData icon, String title, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFF071325),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        children: [
          Icon(icon, color: AppTheme.cyan),

          SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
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
    return Scaffold(
      backgroundColor: Color(0xFF050B18),

      appBar: AppBar(
        backgroundColor: Color(0xFF050B18),
        elevation: 0,

        title: Text("Profile", style: TextStyle(color: Colors.white)),
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator(color: AppTheme.cyan))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),

              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),

                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,

                        colors: [Color(0xFF071325), Color(0xFF0B1A33)],
                      ),

                      border: Border.all(color: AppTheme.cyan.withOpacity(.12)),
                    ),

                    child: Row(
                      children: [
                        Container(
                          height: 70,
                          width: 70,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            gradient: LinearGradient(
                              colors: [AppTheme.cyan, AppTheme.purple],
                            ),
                          ),

                          child: Center(
                            child: Text(
                              (user?['name'] ?? "U")[0].toUpperCase(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                user?['name'] ?? "User",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                "ParkIt Member",
                                style: TextStyle(color: Colors.white60),
                              ),

                              const SizedBox(height: 8),

                              Row(
                                children: [
                                  Icon(
                                    Icons.phone,
                                    color: AppTheme.cyan,
                                    size: 16,
                                  ),

                                  SizedBox(width: 6),

                                  Text(
                                    user?['phoneNumber'] ?? "-",
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  profileTile(
                    Icons.phone,
                    "Phone Number",
                    user?['phoneNumber'] ?? "-",
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),

                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const VehicleManagementScreen(),
                        ),
                      );

                      loadProfile();
                    },

                    child: Container(
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: const Color(0xFF071325),
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Row(
                        children: [
                          Container(
                            width: 55,
                            height: 55,

                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),

                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.cyan.withOpacity(.20),
                                  AppTheme.purple.withOpacity(.12),
                                ],
                              ),
                            ),

                            child: const Icon(
                              Icons.directions_car_filled,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                const Text(
                                  "My Garage",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  "${(user?["vehicles"] ?? []).length} Registered Vehicle${(user?["vehicles"] ?? []).length == 1 ? "" : "s"}",
                                  style: const TextStyle(color: Colors.white60),
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white54,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: const Color(0xFF071325),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          "About ParkIt",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "ParkIt is a smart parking platform that helps users find, book and manage parking spaces easily. Real-time availability, online booking, navigation and parking history make parking faster and hassle-free.",
                          style: TextStyle(color: Colors.white70, height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.logout),

                      label: Text("Logout"),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: Size.fromHeight(55),
                      ),

                      onPressed: () async {
  await ApiService.logout();

  if (!mounted) return;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) => const SplashScreen(),
    ),
    (route) => false,
  );
},
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
