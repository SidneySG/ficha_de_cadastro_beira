import 'package:chokwe_forms/Models/beira/geo_models.dart';

class Coordinate {
  final double latitude;
  final double longitude;

  Coordinate({required this.latitude, required this.longitude});

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class DrawingResult {
  final FeatureCollection parcels;
  final FeatureCollection buildings;
  final bool isFromDrawing;

  DrawingResult({
    required this.parcels,
    required this.buildings,
    required this.isFromDrawing,
  });

  Map<String, dynamic> toJson() {
    return {
      'parcels': parcels.toJson(),
      'buildings': buildings.toJson(),
      'is_from_drawing': isFromDrawing,
    };
  }
}