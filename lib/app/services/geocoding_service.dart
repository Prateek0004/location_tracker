import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/app_constants.dart';

class GeocodingService {
  Future<Map<String, String>> getAddress(double lat, double lng) async {
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=${AppConstants.googleMapApiKey}";

    final response = await http.get(Uri.parse(url));

    final data = jsonDecode(response.body);
    final components = data["results"][0]["address_components"];

    String city = "";
    String state = "";
    String pincode = "";

    for (var c in components) {
      if (c["types"].contains("locality")) city = c["long_name"];
      if (c["types"].contains("administrative_area_level_1"))
        state = c["long_name"];
      if (c["types"].contains("postal_code")) pincode = c["long_name"];
    }

    return {
      "city": city,
      "state": state,
      "pincode": pincode,
    };
  }
}
