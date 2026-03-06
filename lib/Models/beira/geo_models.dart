// class GeoFeature {
//   final String id;
//   final String type;
//   final GeoGeometry geometry;
//   final List<double> bbox;
//   final GeoProperties properties;

//   GeoFeature({
//     required this.id,
//     required this.type,
//     required this.geometry,
//     required this.bbox,
//     required this.properties,
//   });

//   factory GeoFeature.fromJson(Map<String, dynamic> json) {
//     return GeoFeature(
//       id: json['id'] ?? '',
//       type: json['type'] ?? '',
//       geometry: GeoGeometry.fromJson(json['geometry']),
//       bbox: List<double>.from(json['bbox'] ?? []),
//       properties: GeoProperties.fromJson(json['properties'] ?? {}),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'type': type,
//       'geometry': geometry.toJson(),
//       'bbox': bbox,
//       'properties': properties.toJson(),
//     };
//   }
// }

// class GeoGeometry {
//   final String type;
//   final List<List<List<List<double>>>> coordinates;
//   final List<List<List<double>>> polygonCoordinates;

//   GeoGeometry({
//     required this.type,
//     required this.coordinates,
//     required this.polygonCoordinates,
//   });

//   factory GeoGeometry.fromJson(Map<String, dynamic> json) {
//     return GeoGeometry(
//       type: json['type'] ?? '',
//       coordinates: json['type'] == 'MultiPolygon' 
//           ? (json['coordinates'] as List).map((polygon) =>
//               (polygon as List).map((ring) =>
//                   (ring as List).map((coord) =>
//                       List<double>.from(coord)
//                   ).toList()
//               ).toList()
//           ).toList()
//           : [],
//       polygonCoordinates: json['type'] == 'Polygon'
//           ? (json['coordinates'] as List).map((ring) =>
//               (ring as List).map((coord) =>
//                   List<double>.from(coord)
//               ).toList()
//           ).toList()
//           : [],
//     );
//   }

//   Map<String, dynamic> toJson() {
//     if (type == 'MultiPolygon') {
//       return {
//         'type': type,
//         'coordinates': coordinates,
//       };
//     } else {
//       return {
//         'type': type,
//         'coordinates': polygonCoordinates,
//       };
//     }
//   }
// }

// class GeoProperties {
//   final String? userId;
//   final int? status;
//   final int? buildingType;
//   final String? validOn;
//   final double area;
//   final int? uploadId;
//   final String? parcelNumber;
//   final String? parcelPart;
//   final String? talhaoNumber;
//   final String? talhaoPart;

//   GeoProperties({
//     this.userId,
//     this.status,
//     this.buildingType,
//     this.validOn,
//     required this.area,
//     this.uploadId,
//     this.parcelNumber,
//     this.parcelPart,
//     this.talhaoNumber,
//     this.talhaoPart,
//   });

//   factory GeoProperties.fromJson(Map<String, dynamic> json) {
//     return GeoProperties(
//       userId: json['user_id'],
//       status: json['status'],
//       buildingType: json['building_type'],
//       validOn: json['valid_on'],
//       area: (json['area'] as num?)?.toDouble() ?? 0.0,
//       uploadId: json['upload_id'],
//       parcelNumber: json['parcel_number'],
//       parcelPart: json['parcel_part'],
//       talhaoNumber: json['talhao_number'],
//       talhaoPart: json['talhao_part'],
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       if (userId != null) 'user_id': userId,
//       if (status != null) 'status': status,
//       if (buildingType != null) 'building_type': buildingType,
//       if (validOn != null) 'valid_on': validOn,
//       'area': area,
//       if (uploadId != null) 'upload_id': uploadId,
//       if (parcelNumber != null) 'parcel_number': parcelNumber,
//       if (parcelPart != null) 'parcel_part': parcelPart,
//       if (talhaoNumber != null) 'talhao_number': talhaoNumber,
//       if (talhaoPart != null) 'talhao_part': talhaoPart,
//     };
//   }

//   bool get isBuilding => userId != null;
//   bool get isParcel => parcelNumber != null;
// }

// class NearbyFeaturesResponse {
//   final FeatureCollection buildings;
//   final FeatureCollection parcels;
//   final Map<String, dynamic> searchLocation;
//   final Map<String, int> resultsCount;

//   NearbyFeaturesResponse({
//     required this.buildings,
//     required this.parcels,
//     required this.searchLocation,
//     required this.resultsCount,
//   });

//   factory NearbyFeaturesResponse.fromJson(Map<String, dynamic> json) {
//     return NearbyFeaturesResponse(
//       buildings: FeatureCollection.fromJson(json['buildings']),
//       parcels: FeatureCollection.fromJson(json['parcels']),
//       searchLocation: Map<String, dynamic>.from(json['search_location']),
//       resultsCount: Map<String, int>.from(json['results_count']),
//     );
//   }
// }

// class FeatureCollection {
//   final String type;
//   final List<GeoFeature> features;

//   FeatureCollection({
//     required this.type,
//     required this.features,
//   });

//   factory FeatureCollection.fromJson(Map<String, dynamic> json) {
//     return FeatureCollection(
//       type: json['type'],
//       features: (json['features'] as List)
//           .map((feature) => GeoFeature.fromJson(feature))
//           .toList(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'type': type,
//       'features': features.map((feature) => feature.toJson()).toList(),
//     };
//   }
// }


import 'package:google_maps_flutter/google_maps_flutter.dart';

class GeoFeature {
  final String id;
  final String type;
  final GeoGeometry geometry;
  final List<double> bbox;
  final GeoProperties properties;

  GeoFeature({
    required this.id,
    required this.type,
    required this.geometry,
    required this.bbox,
    required this.properties,
  });

  factory GeoFeature.fromJson(Map<String, dynamic> json) {
    return GeoFeature(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      geometry: GeoGeometry.fromJson(json['geometry']),
      bbox: List<double>.from(json['bbox'] ?? []),
      properties: GeoProperties.fromJson(json['properties'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'geometry': geometry.toJson(),
      'bbox': bbox,
      'properties': properties.toJson(),
    };
  }
}

class GeoGeometry {
  final String type;
  final List<List<List<List<double>>>> coordinates;
  final List<List<List<double>>> polygonCoordinates;

  GeoGeometry({
    required this.type,
    required this.coordinates,
    required this.polygonCoordinates,
  });

  factory GeoGeometry.fromJson(Map<String, dynamic> json) {
    return GeoGeometry(
      type: json['type'] ?? '',
      coordinates: json['type'] == 'MultiPolygon' 
          ? (json['coordinates'] as List).map((polygon) =>
              (polygon as List).map((ring) =>
                  (ring as List).map((coord) =>
                      List<double>.from(coord)
                  ).toList()
              ).toList()
          ).toList()
          : [],
      polygonCoordinates: json['type'] == 'Polygon'
          ? (json['coordinates'] as List).map((ring) =>
              (ring as List).map((coord) =>
                  List<double>.from(coord)
              ).toList()
          ).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    if (type == 'MultiPolygon') {
      return {
        'type': type,
        'coordinates': coordinates,
      };
    } else {
      return {
        'type': type,
        'coordinates': polygonCoordinates,
      };
    }
  }

  // Método auxiliar para converter GeoGeometry para List<LatLng>
  List<LatLng> toLatLngList() {
    final List<LatLng> points = [];
    
    // Lógica para MultiPolygon
    if (type == 'MultiPolygon' && coordinates.isNotEmpty) {
      // Para MultiPolygon, pegamos o primeiro anel (exterior) do primeiro polígono
      if (coordinates.first.isNotEmpty && coordinates.first.first.isNotEmpty) {
        for (final coord in coordinates.first.first) {
          // GeoJSON usa [longitude, latitude]
          if (coord.length >= 2) {
            points.add(LatLng(coord[1], coord[0]));
          }
        }
      }
    } 
    // Lógica para Polygon (ou se MultiPolygon falhar)
    else if (polygonCoordinates.isNotEmpty) {
      for (final ring in polygonCoordinates) {
        for (final coord in ring) {
          // GeoJSON usa [longitude, latitude]
          if (coord.length >= 2) {
            points.add(LatLng(coord[1], coord[0]));
          }
        }
        // Para polígonos, geralmente pegamos apenas o primeiro anel (exterior)
        break;
      }
    }
    
    return points;
  }
}

class GeoProperties {
  final String? userId;
  final int? status;
  final int? buildingType;
  final String? validOn;
  final double area;
  final int? uploadId;
  final String? parcelNumber;
  final String? parcelPart;
  final String? talhaoNumber;
  final String? talhaoPart;

  GeoProperties({
    this.userId,
    this.status,
    this.buildingType,
    this.validOn,
    required this.area,
    this.uploadId,
    this.parcelNumber,
    this.parcelPart,
    this.talhaoNumber,
    this.talhaoPart,
  });

  factory GeoProperties.fromJson(Map<String, dynamic> json) {
    return GeoProperties(
      userId: json['user_id'],
      status: json['status'],
      buildingType: json['building_type'],
      validOn: json['valid_on'],
      area: (json['area'] as num?)?.toDouble() ?? 0.0,
      uploadId: json['upload_id'],
      parcelNumber: json['parcel_number'],
      parcelPart: json['parcel_part'],
      talhaoNumber: json['talhao_number'],
      talhaoPart: json['talhao_part'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (userId != null) 'user_id': userId,
      if (status != null) 'status': status,
      if (buildingType != null) 'building_type': buildingType,
      if (validOn != null) 'valid_on': validOn,
      'area': area,
      if (uploadId != null) 'upload_id': uploadId,
      if (parcelNumber != null) 'parcel_number': parcelNumber,
      if (parcelPart != null) 'parcel_part': parcelPart,
      if (talhaoNumber != null) 'talhao_number': talhaoNumber,
      if (talhaoPart != null) 'talhao_part': talhaoPart,
    };
  }

  bool get isBuilding => userId != null;
  bool get isParcel => parcelNumber != null;
}

class NearbyFeaturesResponse {
  final FeatureCollection buildings;
  final FeatureCollection parcels;
  final Map<String, dynamic> searchLocation;
  final Map<String, int> resultsCount;

  NearbyFeaturesResponse({
    required this.buildings,
    required this.parcels,
    required this.searchLocation,
    required this.resultsCount,
  });

  factory NearbyFeaturesResponse.fromJson(Map<String, dynamic> json) {
    return NearbyFeaturesResponse(
      buildings: FeatureCollection.fromJson(json['buildings']),
      parcels: FeatureCollection.fromJson(json['parcels']),
      searchLocation: Map<String, dynamic>.from(json['search_location']),
      resultsCount: Map<String, int>.from(json['results_count']),
    );
  }
}

class FeatureCollection {
  final String type;
  final List<GeoFeature> features;

  FeatureCollection({
    required this.type,
    required this.features,
  });

  factory FeatureCollection.fromJson(Map<String, dynamic> json) {
    return FeatureCollection(
      type: json['type'],
      features: (json['features'] as List)
          .map((feature) => GeoFeature.fromJson(feature))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'features': features.map((feature) => feature.toJson()).toList(),
    };
  }
}
