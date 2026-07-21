import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_logger.dart';
import 'add_vehicle_screen.dart';

class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({super.key});

  @override
  State<VehicleManagementScreen> createState() =>
      _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  List vehicles = [];

  bool isLoading = true;

  final Color background = const Color(0xFF090B10);
  final Color cardColor = const Color(0xFF11151E);
  final Color borderColor = const Color(0xFF242C3B);
  @override
  void initState() {
    super.initState();
    loadVehicles();
  }

  Future<void> loadVehicles() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String? userId = prefs.getString("userId");

      if (userId == null) {
        return;
      }

      var user = await ApiService.getUser(userId);

      if (!mounted) return;

      setState(() {
        vehicles = user?["vehicles"] ?? [];

        isLoading = false;
      });
    } catch (e) {
      AppLogger.debug(e.toString());

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> deleteVehicle(Map vehicle) async {
    bool? confirm = await showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          backgroundColor: cardColor,

          title: const Text(
            "Remove Vehicle",
            style: TextStyle(color: Colors.white),
          ),

          content: const Text(
            "Are you sure you want to remove this vehicle?",
            style: TextStyle(color: Colors.white70),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },

              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text("Remove"),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();

    String userId = prefs.getString("userId")!;

    await ApiService.deleteVehicle(userId, vehicle["vehicleId"]);

    loadVehicles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(colors: [AppTheme.cyan, AppTheme.purple]),
          boxShadow: [
            BoxShadow(color: AppTheme.purple.withOpacity(.25), blurRadius: 18),
          ],
        ),

        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          elevation: 0,

          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddVehicleScreen()),
            );

            loadVehicles();
          },

          icon: const Icon(Icons.add, color: Colors.white),

          label: const Text(
            "Add Vehicle",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),

      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -180,
              right: -120,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF4F7CFF).withOpacity(.18),
                ),
              ),
            ),

            RefreshIndicator(
              color: AppTheme.cyan,

              onRefresh: loadVehicles,

              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.all(22),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(15),

                          onTap: () {
                            Navigator.pop(context);
                          },

                          child: Container(
                            width: 48,
                            height: 48,

                            decoration: BoxDecoration(
                              color: const Color(0xFF151922),

                              borderRadius: BorderRadius.circular(15),
                            ),

                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const Spacer(),

                        Container(
                          width: 48,
                          height: 48,

                          decoration: BoxDecoration(
                            color: const Color(0xFF151922),

                            borderRadius: BorderRadius.circular(15),
                          ),

                          child: const Icon(
                            Icons.directions_car_filled,
                            color: Color(0xFF4F7CFF),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    const Text(
                      "My Garage",

                      style: TextStyle(
                        color: Colors.white,

                        fontSize: 34,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "${vehicles.length} Registered Vehicle${vehicles.length == 1 ? "" : "s"}",

                      style: const TextStyle(
                        color: Colors.white60,

                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 35),
                    if (isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 80),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (vehicles.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 60,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: borderColor),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.directions_car_outlined,
                              size: 80,
                              color: Colors.white38,
                            ),
                            SizedBox(height: 20),
                            Text(
                              "No Vehicles Added",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Tap the Add Vehicle button below to register your first vehicle.",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white60),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: vehicles.length,
                        itemBuilder: (context, index) {
                          final vehicle = vehicles[index];

                          final bool isCar = vehicle["type"] == "FOUR_WHEELER";

                          return Container(
                            margin: const EdgeInsets.only(bottom: 18),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.cyan.withOpacity(.20),
                                        AppTheme.purple.withOpacity(.12),
                                      ],
                                    ),
                                  ),
                                  child: Icon(
                                    isCar
                                        ? Icons.directions_car
                                        : Icons.two_wheeler,
                                    color: AppTheme.cyan,
                                    size: 30,
                                  ),
                                ),

                                const SizedBox(width: 18),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vehicle["vehicleNumber"],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

                                      Text(
                                        isCar ? "Four Wheeler" : "Two Wheeler",
                                        style: const TextStyle(
                                          color: Colors.white60,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                PopupMenuButton<String>(
                                  color: cardColor,

                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: Colors.white,
                                  ),

                                  onSelected: (value) {
                                    if (value == "delete") {
                                      deleteVehicle(vehicle);
                                    }
                                  },

                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: "delete",
                                      child: Row(
                                        children:  [
                                          Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            "Remove Vehicle",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
