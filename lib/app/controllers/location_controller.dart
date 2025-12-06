import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import '../viewmodels/location_viewmodel.dart';

class LocationController extends GetxController {
  final LocationService _locationService = LocationService();
  final LocationViewModel _viewModel = LocationViewModel();
  GoogleMapController? googleMapController;


  Rx<LocationModel?> currentLocation = Rx<LocationModel?>(null);
  RxList<LocationModel> locationHistory = <LocationModel>[].obs;

  Rx<LatLng> mapPosition = const LatLng(0, 0).obs;
  RxBool permissionGranted = false.obs;

  @override
  void onInit() {
    super.onInit();
    initLocationTracking();
  }

  Future<void> initLocationTracking() async {
    permissionGranted.value = await _locationService.requestPermission();
    if (!permissionGranted.value) return;

    _locationService.getPositionStream().listen((pos) async {
      mapPosition.value = LatLng(pos.latitude, pos.longitude);

      final loc = await _viewModel.processLocation(
        pos.latitude,
        pos.longitude,
      );

      currentLocation.value = loc;
      locationHistory.add(loc);
    });
  }
}
