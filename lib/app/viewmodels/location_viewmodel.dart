import 'package:get/get.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';
import '../services/geocoding_service.dart';

class LocationViewModel {
  final LocationService _locationService = LocationService();
  final GeocodingService _geocodingService = GeocodingService();

  Future<LocationModel> processLocation(double lat, double lng) async {
    final address = await _geocodingService.getAddress(lat, lng);

    return LocationModel(
      latitude: lat,
      longitude: lng,
      city: address["city"] ?? "",
      state: address["state"] ?? "",
      pincode: address["pincode"] ?? "",
      timestamp: DateTime.now(),
    );
  }
}
