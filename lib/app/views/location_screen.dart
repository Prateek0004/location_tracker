import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../main.dart';
import '../controllers/location_controller.dart';
import 'history_screen.dart';

class LocationScreen extends StatelessWidget {
  final LocationController controller = Get.put(LocationController());

  void _showThemeBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade600,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Theme Settings",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            Obx(() {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Dark Mode",
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Switch(
                    value: ThemeController.isDark.value,
                    onChanged: (value) {
                      ThemeController.toggleTheme(value);
                    },
                    activeColor: Colors.blueAccent,
                  ),
                ],
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.blueAccent,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            "Live Location Tracker",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () => _showThemeBottomSheet(context),
            ),
          ],
        ),
        body: Obx(() {
          if (!controller.permissionGranted.value) {
            return Center(
              child: Text(
                "Location permission required.",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }

          if (controller.currentLocation.value == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final loc = controller.currentLocation.value!;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: Theme.of(context).brightness == Brightness.dark
                          ? []
                          : [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.07),
                          blurRadius: 12,
                          spreadRadius: 3,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: SizedBox(
                        height: 280,
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: controller.mapPosition.value,
                            zoom: 16,
                          ),
                          myLocationEnabled: true,
                          myLocationButtonEnabled: true,
                          compassEnabled: true,
                          zoomControlsEnabled: false,
                          markers: {
                            Marker(
                              markerId: const MarkerId("current"),
                              position: controller.mapPosition.value,
                            ),
                          },
                          onMapCreated: (controllerMap) async {
                            controller.googleMapController = controllerMap;

                            if (ThemeController.isDark.value) {
                              String style = await DefaultAssetBundle.of(context)
                                  .loadString("assets/map_dark.json");
                              controller.googleMapController!.setMapStyle(style);
                            } else {
                              controller.googleMapController!.setMapStyle(null);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: Theme.of(context).brightness == Brightness.dark
                          ? []
                          : [
                        BoxShadow(
                          color: Colors.black12.withOpacity(0.06),
                          blurRadius: 10,
                          spreadRadius: 3,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Current Location Info",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        _infoRow(context, "Latitude", loc.latitude.toString()),
                        _infoRow(context, "Longitude", loc.longitude.toString()),
                        _infoRow(context, "City", loc.city),
                        _infoRow(context, "State", loc.state),
                        _infoRow(context, "Pincode", loc.pincode),
                        _infoRow(context, "Updated At", loc.timestamp.toString()),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GestureDetector(
                    onTap: () => Get.to(() => HistoryScreen()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: Theme.of(context).brightness == Brightness.dark
                            ? []
                            : [
                          BoxShadow(
                            color: Colors.blueAccent.withOpacity(0.3),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.history, color: Colors.white, size: 26),
                          const SizedBox(width: 10),
                          Text(
                            "View History",
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
