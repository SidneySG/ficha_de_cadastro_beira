import 'package:geolocator/geolocator.dart';
import 'dart:math';

class LocationServices {
  Future<Position> determinePosition() async {
    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  double _degToRad(double deg) {
    return deg * pi / 180;
  }

  double polygonArea(List<List<dynamic>> coords) {
    List<List<double>> coordsRad = coords
        .map((coord) => [_degToRad(coord[0]), _degToRad(coord[1])])
        .toList();

    const double R = 6378137;

    double areaOfPolygon(List<List<double>> coords) {
      int n = coords.length;
      double area = 0.0;
      for (int i = 0; i < n; i++) {
        double lat1 = coords[i][0];
        double lon1 = coords[i][1];
        double lat2 = coords[(i + 1) % n][0];
        double lon2 = coords[(i + 1) % n][1];
        area += (lon2 - lon1) * (2 + sin(lat1) + sin(lat2));
      }
      area = (area.abs() * (R * R)) / 2;
      return area;
    }

    return areaOfPolygon(coordsRad);
  }
}
