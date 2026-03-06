import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GeoUtils {
  static List<LatLng> geometryToLatLng(GeoGeometry geometry) {
    if (geometry.type == 'Polygon' && geometry.polygonCoordinates.isNotEmpty) {
      return geometry.polygonCoordinates[0].map((coord) {
        return LatLng(coord[1], coord[0]);
      }).toList();
    } else if (geometry.type == 'MultiPolygon' && geometry.coordinates.isNotEmpty) {
      return geometry.coordinates[0][0].map((coord) {
        return LatLng(coord[1], coord[0]);
      }).toList();
    }
    return [];
  }

  /// Verifica se um edifício está dentro de uma parcela usando múltiplos pontos de teste
  static bool isBuildingInsideParcel(GeoFeature building, GeoFeature parcel) {
    try {
      // Validações básicas
      if (!_isValidPolygon(building.geometry) || !_isValidPolygon(parcel.geometry)) {
        return false;
      }

      final buildingPolygon = geometryToLatLng(building.geometry);
      final parcelPolygon = geometryToLatLng(parcel.geometry);

      // Estratégia 1: Teste do centróide (rápido)
      final buildingCentroid = getCentroid(building.geometry);
      if (!isPointInPolygon(buildingCentroid, parcelPolygon)) {
        return false;
      }

      // Estratégia 2: Teste de múltiplos pontos do edifício (mais preciso)
      final testPoints = _getBuildingTestPoints(buildingPolygon);
      int pointsInside = 0;

      for (final point in testPoints) {
        if (isPointInPolygon(point, parcelPolygon)) {
          pointsInside++;
        }
      }

      // Considera o edifício dentro se pelo menos 80% dos pontos de teste estiverem dentro
      // Isso lida com casos onde o edifício está majoritariamente dentro da parcela
      final double insideRatio = pointsInside / testPoints.length;
      return insideRatio >= 0.8;

    } catch (e) {
      print('Error in isBuildingInsideParcel: $e');
      return false;
    }
  }

  /// Gera pontos de teste para o edifício (centróide + vértices + pontos intermediários)
  static List<LatLng> _getBuildingTestPoints(List<LatLng> buildingPolygon) {
    final points = <LatLng>[];
    
    if (buildingPolygon.isEmpty) return points;

    // Adiciona o centróide
    points.add(getCentroidFromPolygon(buildingPolygon));

    // Adiciona todos os vértices
    points.addAll(buildingPolygon);

    // Adiciona pontos intermediários para edifícios grandes/complexos
    if (buildingPolygon.length > 4) {
      for (int i = 0; i < buildingPolygon.length; i++) {
        final nextIndex = (i + 1) % buildingPolygon.length;
        final midPoint = LatLng(
          (buildingPolygon[i].latitude + buildingPolygon[nextIndex].latitude) / 2,
          (buildingPolygon[i].longitude + buildingPolygon[nextIndex].longitude) / 2,
        );
        points.add(midPoint);
      }
    }

    return points;
  }

  /// Versão melhorada do algoritmo point-in-polygon
  static bool isPointInPolygon(LatLng point, List<LatLng> polygon) {
    if (polygon.length < 3) return false;
    
    // Verifica se o ponto está dentro da bounding box do polígono (otimização)
    if (!_isPointInBoundingBox(point, polygon)) {
      return false;
    }

    bool inside = false;
    final double x = point.longitude;
    final double y = point.latitude;
    
    int j = polygon.length - 1;
    for (int i = 0; i < polygon.length; i++) {
      final double xi = polygon[i].longitude;
      final double yi = polygon[i].latitude;
      final double xj = polygon[j].longitude;
      final double yj = polygon[j].latitude;
      
      // Verifica se o ponto está em um vértice
      if (xi == x && yi == y) return true;
      
      // Verifica se o ponto está na aresta
      if (_isPointOnLineSegment(LatLng(yi, xi), LatLng(yj, xj), point)) {
        return true;
      }
      
      // Algoritmo ray casting melhorado
      if ((yi > y) != (yj > y)) {
        final double slope = (x - xi) * (yj - yi) - (xj - xi) * (y - yi);
        
        if (slope == 0) {
          // Ponto está na linha
          return true;
        }
        if ((slope < 0) != (yj < yi)) {
          inside = !inside;
        }
      }
      j = i;
    }
    
    return inside;
  }

  /// Verifica se o ponto está na bounding box do polígono (otimização)
  static bool _isPointInBoundingBox(LatLng point, List<LatLng> polygon) {
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;
    
    for (final vertex in polygon) {
      if (vertex.latitude < minLat) minLat = vertex.latitude;
      if (vertex.latitude > maxLat) maxLat = vertex.latitude;
      if (vertex.longitude < minLng) minLng = vertex.longitude;
      if (vertex.longitude > maxLng) maxLng = vertex.longitude;
    }
    
    return point.latitude >= minLat && 
           point.latitude <= maxLat && 
           point.longitude >= minLng && 
           point.longitude <= maxLng;
  }

  /// Verifica se o ponto está em um segmento de linha
  static bool _isPointOnLineSegment(LatLng a, LatLng b, LatLng point) {
    // Verifica se o ponto está colinear com a-b
    final double crossProduct = (point.longitude - a.longitude) * (b.latitude - a.latitude) - 
                               (point.latitude - a.latitude) * (b.longitude - a.longitude);
    
    if (crossProduct.abs() > 1e-9) return false;
    
    // Verifica se está entre a e b
    final double dotProduct = (point.longitude - a.longitude) * (b.longitude - a.longitude) + 
                             (point.latitude - a.latitude) * (b.latitude - a.latitude);
    
    if (dotProduct < 0) return false;
    
    final double squaredLength = (b.longitude - a.longitude) * (b.longitude - a.longitude) + 
                                (b.latitude - a.latitude) * (b.latitude - a.latitude);
    
    return dotProduct <= squaredLength;
  }

  /// Valida se a geometria forma um polígono válido
  static bool _isValidPolygon(GeoGeometry geometry) {
    try {
      final points = geometryToLatLng(geometry);
      if (points.length < 3) return false;
      
      // Verifica se o polígono é fechado (primeiro e último ponto iguais)
      final first = points.first;
      final last = points.last;
      final isClosed = (first.latitude - last.latitude).abs() < 1e-9 && 
                      (first.longitude - last.longitude).abs() < 1e-9;
      
      return isClosed;
    } catch (e) {
      return false;
    }
  }

  static LatLng getCentroid(GeoGeometry geometry) {
    return getCentroidFromPolygon(geometryToLatLng(geometry));
  }

  static LatLng getCentroidFromPolygon(List<LatLng> polygon) {
    if (polygon.isEmpty) return LatLng(0, 0);
    
    // Para polígonos fechados, ignora o último ponto se for igual ao primeiro
    final effectivePolygon = polygon.length > 1 && 
                            _arePointsEqual(polygon.first, polygon.last) 
                            ? polygon.sublist(0, polygon.length - 1) 
                            : polygon;
    
    if (effectivePolygon.isEmpty) return LatLng(0, 0);
    
    double sumLat = 0;
    double sumLng = 0;
    
    for (final point in effectivePolygon) {
      sumLat += point.latitude;
      sumLng += point.longitude;
    }
    
    return LatLng(sumLat / effectivePolygon.length, sumLng / effectivePolygon.length);
  }

  static bool _arePointsEqual(LatLng a, LatLng b) {
    return (a.latitude - b.latitude).abs() < 1e-9 && 
           (a.longitude - b.longitude).abs() < 1e-9;
  }

  static double calculateArea(List<LatLng> polygon) {
    if (polygon.length < 3) return 0.0;
    
    // Usa apenas os pontos únicos (ignora ponto de fechamento se presente)
    final effectivePolygon = polygon.length > 1 && 
                            _arePointsEqual(polygon.first, polygon.last) 
                            ? polygon.sublist(0, polygon.length - 1) 
                            : polygon;
    
    if (effectivePolygon.length < 3) return 0.0;
    
    double area = 0.0;
    for (int i = 0; i < effectivePolygon.length; i++) {
      final j = (i + 1) % effectivePolygon.length;
      area += effectivePolygon[i].longitude * effectivePolygon[j].latitude;
      area -= effectivePolygon[j].longitude * effectivePolygon[i].latitude;
    }
    
    return area.abs() / 2.0;
  }


  static double calculatePolygonArea(List<LatLng> polygon) {
    if (polygon.length < 3) return 0.0;
    
    double area = 0.0;
    for (int i = 0; i < polygon.length; i++) {
      final j = (i + 1) % polygon.length;
      area += polygon[i].latitude * polygon[j].longitude;
      area -= polygon[j].latitude * polygon[i].longitude;
    }
    
    area = area.abs() / 2.0;
    // Conversão para metros quadrados (aproximação)
    return area * 111319.9 * 111319.9;
  }

  static void debugBuildingParcelRelation(GeoFeature building, GeoFeature parcel) {
    final buildingPolygon = geometryToLatLng(building.geometry);
    final parcelPolygon = geometryToLatLng(parcel.geometry);
    final centroid = getCentroid(building.geometry);
    
    print('=== DEBUG Building-Parcel Relation ===');
    print('Building ID: ${building.id}');
    print('Parcel ID: ${parcel.id}');
    print('Building vertices: ${buildingPolygon.length}');
    print('Parcel vertices: ${parcelPolygon.length}');
    print('Building centroid: (${centroid.latitude}, ${centroid.longitude})');
    print('Centroid in parcel: ${isPointInPolygon(centroid, parcelPolygon)}');
    print('=====================================');
  }
}