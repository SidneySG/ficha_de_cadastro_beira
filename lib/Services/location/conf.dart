import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:geolocator/geolocator.dart';

class LocationConf {
  verifyPermission() async {
    bool serviceEnabled;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return StatusConstants().locationPermissionDisabled;
    }
    return StatusConstants().locationPermissionEnabled;
  }

  requestPermission() async {
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return StatusConstants().locationPermissionDenied;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }
    return StatusConstants().locationPermissionAccept;
  }
}
