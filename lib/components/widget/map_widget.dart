// // Atualize o map_widget.dart
// import 'package:chokwe_forms/Models/beira/geo_models.dart';
// import 'package:chokwe_forms/components/widget/map_loading_widget.dart';
// import 'package:chokwe_forms/utils/geo_utils.dart';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// class MapWidget extends StatefulWidget {
//   final List<GeoFeature> parcels;
//   final List<GeoFeature> buildings;
//   final Function(GeoFeature)? onFeatureTap;
//   final bool isDrawingMode;
//   final List<LatLng>? drawnPolygon;
//   final Function(LatLng)? onMapTap;
//   final LatLng? initialCenter;
//   final bool isLoading;
//   final int loadedFeatures;
//   final int totalFeatures;
//   final Set<Marker> drawingMarkers;
//   final Set<Polyline> drawingPolylines;
//   final Function(String featureId, bool isParcel)? onDrawnFeatureTap;

//   const MapWidget({
//     Key? key,
//     required this.parcels,
//     required this.buildings,
//     this.onFeatureTap,
//     this.isDrawingMode = false,
//     this.drawnPolygon,
//     this.onMapTap,
//     this.initialCenter,
//     this.isLoading = false,
//     this.loadedFeatures = 0,
//     this.totalFeatures = 0,
//     this.drawingMarkers = const {},
//     this.drawingPolylines = const {},
//     this.onDrawnFeatureTap,
//   }) : super(key: key);

//   @override
//   _MapWidgetState createState() => _MapWidgetState();
// }

// class _MapWidgetState extends State<MapWidget> {
//   late GoogleMapController _mapController;
//   final Set<Polygon> _polygons = {};
//   final Set<Marker> _markers = {};
//   LatLng? _currentCenter;
//   BitmapDescriptor? _parcelMarkerIcon;
//   BitmapDescriptor? _buildingMarkerIcon;
//   BitmapDescriptor? _buildingInParcelMarkerIcon;

//   @override
//   void initState() {
//     super.initState();
//     _currentCenter = widget.initialCenter ?? const LatLng(-19.831329564214855, 34.861873615913154);
//     _createCustomMarkers();
//     _updateMapOverlays();
//   }

//   Future<void> _createCustomMarkers() async {
//     _parcelMarkerIcon = await BitmapDescriptor.fromAssetImage(
//       ImageConfiguration(size: Size(48, 48)),
//       'lib/components/assets/icons/parcel_marker_1.png',
//     );

//     _buildingMarkerIcon = await BitmapDescriptor.fromAssetImage(
//       ImageConfiguration(size: Size(60, 60)),
//       'lib/components/assets/icons/building_marker_1.png',
//     );

//     _buildingInParcelMarkerIcon = await BitmapDescriptor.fromAssetImage(
//       ImageConfiguration(size: Size(60, 60)),
//       'lib/components/assets/icons/building_in_parcel_marker_1.png',
//     );

//     if (_parcelMarkerIcon == null) {
//       _parcelMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
//     }
//     if (_buildingMarkerIcon == null) {
//       _buildingMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
//     }
//     if (_buildingInParcelMarkerIcon == null) {
//       _buildingInParcelMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
//     }

//     _updateMapOverlays();
//   }

//   @override
//   void didUpdateWidget(MapWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.parcels != widget.parcels || 
//         oldWidget.buildings != widget.buildings ||
//         oldWidget.drawnPolygon != widget.drawnPolygon) {
//       _updateMapOverlays();
//     }
//   }

//   void _updateMapOverlays() {
//     if (!mounted) return;

//     _polygons.clear();
//     _markers.clear();

//     for (int i = 0; i < widget.parcels.length; i++) {
//       final parcel = widget.parcels[i];
//       _addParcelToMap(parcel, i);
//     }

//     for (int i = 0; i < widget.buildings.length; i++) {
//       final building = widget.buildings[i];
//       _addBuildingToMap(building, i);
//     }

//     // Adiciona polígono de desenho
//     if (widget.isDrawingMode && widget.drawnPolygon != null && widget.drawnPolygon!.isNotEmpty) {
//       // _addDrawnPolygon();
//       _addDashedPolygon(widget.drawnPolygon!);
//     }

//     setState(() {});
//   }


//   Set<Polygon> _buildPolygons() {
//   final polygons = <Polygon>{};
  
//   // Parcelas
//   for (final parcel in widget.parcels) {
//     final points = _convertGeoPointsToLatLng(parcel);
//     final isDrawn = parcel.id.startsWith('Drawn_');
    
//     polygons.add(
//       Polygon(
//         polygonId: PolygonId('parcel_${parcel.id}'),
//         points: points,
//         strokeWidth: isDrawn ? 3 : 2,
//         strokeColor: isDrawn ? Colors.blue : Colors.green,
//         fillColor: isDrawn ? Colors.blue.withOpacity(0.2) : Colors.green.withOpacity(0.2),
//         onTap: () {
//           if (widget.onDrawnFeatureTap != null && isDrawn) {
//             widget.onDrawnFeatureTap!(parcel.id, true);
//           } else if (widget.onFeatureTap != null) {
//             widget.onFeatureTap!(parcel);
//           }
//         },
//       ),
//     );
//   }
  

//   for (final building in widget.buildings) {
//     final points = _convertGeoPointsToLatLng(building);
//     final isDrawn = building.properties.userId == 'user_drawn';
    
//     polygons.add(
//       Polygon(
//         polygonId: PolygonId('building_${building.id}'),
//         points: points,
//         strokeWidth: isDrawn ? 3 : 2,
//         strokeColor: isDrawn ? Colors.orange : Colors.red,
//         fillColor: isDrawn ? Colors.orange.withOpacity(0.3) : Colors.red.withOpacity(0.3),
//         onTap: () {
//           if (widget.onDrawnFeatureTap != null && isDrawn) {
//             widget.onDrawnFeatureTap!(building.id, false);
//           } else if (widget.onFeatureTap != null) {
//             widget.onFeatureTap!(building);
//           }
//         },
//       ),
//     );
//   }
  
//   // Polígono sendo desenhado (se houver pontos)
//   if (widget.drawnPolygon!.isNotEmpty && widget.isDrawingMode) {
//     polygons.add(
//       Polygon(
//         polygonId: PolygonId('drawing_polygon'),
//         points: widget.drawnPolygon!,
//         strokeWidth: 4,
//         strokeColor: Colors.purple,
//         fillColor: Colors.purple.withOpacity(0.3),
//       ),
//     );
//   }
  
//   return polygons;
// }

// List<LatLng> _convertGeoPointsToLatLng(GeoFeature feature) {
//   try {
//     // Primeiro tenta usar polygonCoordinates (formato mais comum)
//     if (feature.geometry.polygonCoordinates.isNotEmpty) {
//       return _extractLatLngFromPolygonCoordinates(feature.geometry.polygonCoordinates);
//     }
    
//     // Se não, tenta usar coordinates diretamente
//     if (feature.geometry.coordinates.isNotEmpty) {
//       return _extractLatLngFromCoordinates(feature.geometry.coordinates);
//     }
//   } catch (e) {
//     print('Error converting geo points for feature ${feature.id}: $e');
//     print('Geometry type: ${feature.geometry.type}');
//     print('Coordinates: ${feature.geometry.coordinates}');
//     print('Polygon coordinates: ${feature.geometry.polygonCoordinates}');
//   }
  
//   return [];
// }

// // Método auxiliar para extrair LatLng de polygonCoordinates
// List<LatLng> _extractLatLngFromPolygonCoordinates(List<List<List<dynamic>>> polygonCoords) {
//   final List<LatLng> points = [];
  
//   for (final ring in polygonCoords) {
//     for (final coord in ring) {
//       if (coord.length >= 2) {
//         final lat = _parseCoordinate(coord[1]);
//         final lng = _parseCoordinate(coord[0]);
//         points.add(LatLng(lat, lng));
//       }
//     }
//     // Para polígonos, geralmente pegamos apenas o primeiro anel (exterior)
//     break;
//   }
  
//   return points;
// }

// // Método auxiliar para extrair LatLng de coordinates (formato genérico)
// List<LatLng> _extractLatLngFromCoordinates(List<dynamic> coordinates) {
//   final List<LatLng> points = [];
  
//   void processCoordinate(dynamic coord) {
//     if (coord is List) {
//       if (coord.isNotEmpty && coord[0] is List) {
//         // Coordenadas aninhadas: [[lng, lat], [lng, lat], ...]
//         for (final subCoord in coord) {
//           processCoordinate(subCoord);
//         }
//       } else if (coord.length >= 2) {
//         // Coordenada simples: [lng, lat]
//         final lng = _parseCoordinate(coord[0]);
//         final lat = _parseCoordinate(coord[1]);
//         points.add(LatLng(lat, lng));
//       }
//     }
//   }
  
//   processCoordinate(coordinates);
//   return points;
// }

// // Método seguro para converter coordenadas para double
// double _parseCoordinate(dynamic value) {
//   if (value == null) return 0.0;
  
//   if (value is double) return value;
//   if (value is int) return value.toDouble();
//   if (value is String) return double.tryParse(value) ?? 0.0;
  
//   return 0.0;
// }

//   void _addParcelToMap(GeoFeature parcel, int index) {
//     final polygon = Polygon(
//       polygonId: PolygonId('parcel_$index'),
//       points: _convertToLatLngList(parcel.geometry),
//       fillColor: Color(0xFF4CAF50).withOpacity(0.15),
//       strokeColor: Color(0xFF2E7D32),
//       strokeWidth: 2,
//       consumeTapEvents: true,
//       onTap: () => widget.onFeatureTap?.call(parcel),
//     );
//     _polygons.add(polygon);

//     final area = parcel.properties.area;
//     if (area > 100) {
//       final centroid = GeoUtils.getCentroid(parcel.geometry);
//       final marker = Marker(
//         markerId: MarkerId('parcel_marker_$index'),
//         position: centroid,
//         icon: _parcelMarkerIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
//         infoWindow: InfoWindow(
//           title: 'Parcela ${parcel.properties.parcelNumber ?? 'N/A'}',
//           snippet: 'Área: ${area.toStringAsFixed(0)} m²',
//         ),
//         onTap: () => widget.onFeatureTap?.call(parcel),
//         anchor: Offset(0.5, 0.5),
//       );
//       _markers.add(marker);
//     }
//   }


//   Set<Marker> _buildMarkers() {
//     final markers = <Marker>{};
    
//     // Adicionar marcadores de desenho
//     markers.addAll(widget.drawingMarkers);
    
//     return markers;
//   }

//   // Set<Polygon> _buildPolygons() {
//   //   final polygons = <Polygon>{};
    
//   //   // Parcelas
//   //   for (final parcel in widget.parcels) {
//   //     final points = _convertGeoPointsToLatLng(parcel);
//   //     if (points.length < 3) continue;
      
//   //     final isDrawn = parcel.id.startsWith('Drawn_');
      
//   //     polygons.add(
//   //       Polygon(
//   //         polygonId: PolygonId('parcel_${parcel.id}'),
//   //         points: points,
//   //         strokeWidth: isDrawn ? 3 : 2,
//   //         strokeColor: isDrawn ? Colors.blue : Colors.green,
//   //         fillColor: isDrawn ? Colors.blue.withOpacity(0.2) : Colors.green.withOpacity(0.2),
//   //         onTap: () {
//   //           if (widget.onDrawnFeatureTap != null && isDrawn) {
//   //             widget.onDrawnFeatureTap!(parcel.id, true);
//   //           } else if (widget.onFeatureTap != null) {
//   //             widget.onFeatureTap!(parcel);
//   //           }
//   //         },
//   //       ),
//   //     );
//   //   }
    
//   //   // Edifícios
//   //   for (final building in widget.buildings) {
//   //     final points = _convertGeoPointsToLatLng(building);
//   //     if (points.length < 3) continue;
      
//   //     final isDrawn = building.properties.userId == 'user_drawn';
      
//   //     polygons.add(
//   //       Polygon(
//   //         polygonId: PolygonId('building_${building.id}'),
//   //         points: points,
//   //         strokeWidth: isDrawn ? 3 : 2,
//   //         strokeColor: isDrawn ? Colors.orange : Colors.red,
//   //         fillColor: isDrawn ? Colors.orange.withOpacity(0.3) : Colors.red.withOpacity(0.3),
//   //         onTap: () {
//   //           if (widget.onDrawnFeatureTap != null && isDrawn) {
//   //             widget.onDrawnFeatureTap!(building.id, false);
//   //           } else if (widget.onFeatureTap != null) {
//   //             widget.onFeatureTap!(building);
//   //           }
//   //         },
//   //       ),
//   //     );
//   //   }
    
//   //   // Polígono sendo desenhado (se houver pontos)
//   //   if (widget.drawnPolygon!.isNotEmpty && widget.isDrawingMode) {
//   //     polygons.add(
//   //       Polygon(
//   //         polygonId: PolygonId('drawing_polygon'),
//   //         points: widget.drawnPolygon!,
//   //         strokeWidth: 4,
//   //         strokeColor: Colors.purple,
//   //         fillColor: Colors.purple.withOpacity(0.3),
//   //       ),
//   //     );
//   //   }
    
//   //   return polygons;
//   // }

//   Set<Polyline> _buildPolylines() {
//     final polylines = <Polyline>{};
    
//     // Adicionar polilinhas de desenho
//     polylines.addAll(widget.drawingPolylines);
    
//     return polylines;
//   }

//   Widget _buildLoadingIndicator() {
//     if (!widget.isLoading || widget.totalFeatures == 0) return SizedBox.shrink();
    
//     final progress = widget.totalFeatures > 0 
//         ? widget.loadedFeatures / widget.totalFeatures 
//         : 0.0;
    
//     return Card(
//       elevation: 4,
//       child: Padding(
//         padding: EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Carregando dados do mapa...',
//               style: TextStyle(fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 8),
//             LinearProgressIndicator(
//               value: progress,
//               backgroundColor: Colors.grey[300],
//               valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
//             ),
//             SizedBox(height: 4),
//             Text(
//               '${widget.loadedFeatures} / ${widget.totalFeatures} elementos',
//               style: TextStyle(fontSize: 12, color: Colors.grey),
//             ),
//           ],
//         ),
//       ),
//     );
//   }


//   void _addBuildingToMap(GeoFeature building, int index) {
//     final isInsideParcel = _isBuildingInsideAnyParcel(building);
    
//     final polygon = Polygon(
//       polygonId: PolygonId('building_$index'),
//       points: _convertToLatLngList(building.geometry),
//       fillColor: isInsideParcel 
//           ? Color(0xFFFF9800).withOpacity(0.3) 
//           : Color(0xFF2196F3).withOpacity(0.3), 
//       strokeColor: isInsideParcel ? Color(0xFFF57C00) : Color(0xFF1976D2),
//       strokeWidth: 1,
//       consumeTapEvents: true,
//       onTap: () => widget.onFeatureTap?.call(building),
//     );
//     _polygons.add(polygon);

//     final centroid = GeoUtils.getCentroid(building.geometry);
//     final marker = Marker(
//       markerId: MarkerId('building_marker_$index'),
//       position: centroid,
//       icon: isInsideParcel 
//           ? _buildingInParcelMarkerIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange)
//           : _buildingMarkerIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
//       infoWindow: InfoWindow(
//         title: 'Edifício',
//         snippet: 'Área: ${building.properties.area.toStringAsFixed(0)} m²',
//       ),
//       onTap: () => widget.onFeatureTap?.call(building),
//       anchor: Offset(0.5, 0.5),
//     );
//     _markers.add(marker);
//   }

//   void _addDrawnPolygon() {
//     final drawnPolygon = Polygon(
//       polygonId: const PolygonId('drawn_polygon'),
//       points: widget.drawnPolygon!,
//       fillColor: Color(0xFFFF5722).withOpacity(0.2),
//       strokeColor: Color(0xFFFF5722),
//       strokeWidth: 2,
//     );
//     _polygons.add(drawnPolygon);
//   }


//   void _addDashedPolygon(List<LatLng> points) {
//   if (points.length < 2) return;

//   for (int i = 0; i < points.length - 1; i++) {
//     final start = points[i];
//     final end = points[i + 1];
    
//     if (i % 2 == 0) {
//       final linePolygon = Polygon(
//         polygonId: PolygonId('dashed_segment_$i'),
//         points: [start, end],
//         strokeColor: Color(0xFFFF5722),
//         strokeWidth: 2,
//         fillColor: Colors.transparent,
//         geodesic: true,
//       );
//       _polygons.add(linePolygon);
//     }
//   }
  
//   if (points.length > 2) {
//     final start = points.last;
//     final end = points.first;
//     final linePolygon = Polygon(
//       polygonId: PolygonId('dashed_segment_close'),
//       points: [start, end],
//       strokeColor: Color(0xFFFF5722),
//       strokeWidth: 2,
//       fillColor: Colors.transparent,
//       geodesic: true,
//     );
//     _polygons.add(linePolygon);
//   }
// }

//   List<LatLng> _convertToLatLngList(GeoGeometry geometry) {
//     if (geometry.type == 'Polygon' && geometry.polygonCoordinates.isNotEmpty) {
//       return geometry.polygonCoordinates[0].map((coord) {
//         return LatLng(coord[1], coord[0]);
//       }).toList();
//     } else if (geometry.type == 'MultiPolygon' && geometry.coordinates.isNotEmpty) {
//       return geometry.coordinates[0][0].map((coord) {
//         return LatLng(coord[1], coord[0]);
//       }).toList();
//     }
//     return [];
//   }

//   bool _isBuildingInsideAnyParcel(GeoFeature building) {
//     for (final parcel in widget.parcels) {
//       if (GeoUtils.isBuildingInsideParcel(building, parcel)) {
//         return true;
//       }
//     }
//     return false;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         GoogleMap(
//           onMapCreated: (GoogleMapController controller) {
//             _mapController = controller;
//           },
//           initialCameraPosition: CameraPosition(
//             target: _currentCenter!,
//             zoom: 18,
//           ),
//           mapType: MapType.satellite,
//           polygons: _polygons,
//           markers: _markers,
//           onTap: widget.isDrawingMode ? widget.onMapTap : null,
//           myLocationEnabled: true,
//           myLocationButtonEnabled: true,
//           zoomControlsEnabled: true,
//           mapToolbarEnabled: true,
//           buildingsEnabled: true,
//           rotateGesturesEnabled: true,
//           tiltGesturesEnabled: true,
//           scrollGesturesEnabled: true,
//           zoomGesturesEnabled: true,
//         ),

//         if (widget.isLoading && widget.totalFeatures > 0)
//           ProgressiveLoadingOverlay(
//             totalItems: widget.totalFeatures,
//             loadedItems: widget.loadedFeatures,
//             message: 'Carregando elementos do mapa...',
//           ),

//         if (widget.isDrawingMode)
//           Positioned(
//             top: 16,
//             right: 16,
//             child: _buildDrawingModeIndicator(),
//           ),

//         // Legenda do mapa
//         Positioned(
//           bottom: 16,
//           left: 16,
//           child: _buildMapLegend(),
//         ),
//       ],
//     );
//   }

//   Widget _buildDrawingModeIndicator() {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.orange.withOpacity(0.9),
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black26,
//             blurRadius: 8,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.edit, color: Colors.white, size: 16),
//           SizedBox(width: 6),
//           Text(
//             'Modo Desenho',
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.bold,
//               fontSize: 12,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMapLegend() {
//     return Container(
//       padding: EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.9),
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 8,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text(
//             'Legenda:',
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 12,
//               color: Colors.grey[700],
//             ),
//           ),
//           SizedBox(height: 6),
//           _buildLegendItem('Parcela', Colors.green),
//           _buildLegendItem('Edifício Livre', Colors.blue),
//           _buildLegendItem('Edifício em Parcela', Colors.orange),
//         ],
//       ),
//     );
//   }

//   Widget _buildLegendItem(String text, Color color) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 2),
//       child: Row(
//         children: [
//           Container(
//             width: 12,
//             height: 12,
//             decoration: BoxDecoration(
//               color: color,
//               shape: BoxShape.circle,
//             ),
//           ),
//           SizedBox(width: 6),
//           Text(
//             text,
//             style: TextStyle(
//               fontSize: 10,
//               color: Colors.grey[600],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Métodos públicos para controle da câmera
//   void moveCamera(LatLng target, {double zoom = 16.0}) {
//     _mapController.animateCamera(
//       CameraUpdate.newCameraPosition(
//         CameraPosition(target: target, zoom: zoom),
//       ),
//     );
//   }

//   void fitBounds(List<GeoFeature> features) {
//     if (features.isEmpty) return;

//     double minLat = 90.0;
//     double maxLat = -90.0;
//     double minLng = 180.0;
//     double maxLng = -180.0;

//     for (final feature in features) {
//       final points = _convertToLatLngList(feature.geometry);
//       for (final point in points) {
//         if (point.latitude < minLat) minLat = point.latitude;
//         if (point.latitude > maxLat) maxLat = point.latitude;
//         if (point.longitude < minLng) minLng = point.longitude;
//         if (point.longitude > maxLng) maxLng = point.longitude;
//       }
//     }

//     final bounds = LatLngBounds(
//       southwest: LatLng(minLat, minLng),
//       northeast: LatLng(maxLat, maxLng),
//     );

//     _mapController.animateCamera(
//       CameraUpdate.newLatLngBounds(bounds, 50.0),
//     );
//   }

//   @override
//   void dispose() {
//     _mapController.dispose();
//     super.dispose();
//   }

   
// }



import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:chokwe_forms/components/widget/map_loading_widget.dart';
import 'package:chokwe_forms/utils/geo_utils.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:chokwe_forms/components/widget/drawing_panel.dart'; 

class MapWidget extends StatefulWidget {
  final List<GeoFeature> parcels;
  final List<GeoFeature> buildings;
  final Function(GeoFeature)? onFeatureTap;
  final bool isDrawingMode;
  final List<LatLng>? drawnPolygon;
  final Function(LatLng)? onMapTap;
  final LatLng? initialCenter;
  final bool isLoading;
  final int loadedFeatures;
  final int totalFeatures;
  final Set<Marker> drawingMarkers;
  final Set<Polyline> drawingPolylines;
  final Function(String featureId, bool isParcel)? onDrawnFeatureTap;
  final DrawingState currentDrawingState; // Novo

  const MapWidget({
    Key? key,
    required this.parcels,
    required this.buildings,
    this.onFeatureTap,
    this.isDrawingMode = false,
    this.drawnPolygon,
    this.onMapTap,
    this.initialCenter,
    this.isLoading = false,
    this.loadedFeatures = 0,
    this.totalFeatures = 0,
    this.drawingMarkers = const {},
    this.drawingPolylines = const {},
    this.onDrawnFeatureTap,
    this.currentDrawingState = DrawingState.initial, // Novo
  }) : super(key: key);

  @override
  _MapWidgetState createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  late GoogleMapController _mapController;
  final Set<Polygon> _polygons = {};
  final Set<Marker> _markers = {};
  LatLng? _currentCenter;
  BitmapDescriptor? _parcelMarkerIcon;
  BitmapDescriptor? _buildingMarkerIcon;
  BitmapDescriptor? _buildingInParcelMarkerIcon;

  // Listas para armazenar as features desenhadas (GeoFeature)
  final List<GeoFeature> _drawnParcels = [];
  final List<GeoFeature> _drawnBuildings = [];

  @override
  void initState() {
    super.initState();
    _currentCenter = widget.initialCenter ?? const LatLng(-19.831329564214855, 34.861873615913154);
    _createCustomMarkers();
    _updateMapOverlays();
  }

  Future<void> _createCustomMarkers() async {
    _parcelMarkerIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      'lib/components/assets/icons/parcel_marker_1.png',
    );

    _buildingMarkerIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(60, 60)),
      'lib/components/assets/icons/building_marker_1.png',
    );

    _buildingInParcelMarkerIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(60, 60)),
      'lib/components/assets/icons/building_in_parcel_marker_1.png',
    );

    if (_parcelMarkerIcon == null) {
      _parcelMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
    }
    if (_buildingMarkerIcon == null) {
      _buildingMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }
    if (_buildingInParcelMarkerIcon == null) {
      _buildingInParcelMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    }

    _updateMapOverlays();
  }

  @override
  void didUpdateWidget(MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.parcels != widget.parcels || 
        oldWidget.buildings != widget.buildings ||
        oldWidget.drawnPolygon != widget.drawnPolygon ||
        oldWidget.currentDrawingState != widget.currentDrawingState) {
      _updateMapOverlays();
    }
  }

  void _updateMapOverlays() {
    if (!mounted) return;

    // O _buildPolygons agora lida com todas as features (carregadas e desenhadas)
    _polygons.clear();
    _markers.clear();

    // Adiciona features carregadas
    for (int i = 0; i < widget.parcels.length; i++) {
      final parcel = widget.parcels[i];
      _addParcelMarkerToMap(parcel, i);
    }

    for (int i = 0; i < widget.buildings.length; i++) {
      final building = widget.buildings[i];
      _addBuildingMarkerToMap(building, i);
    }

    setState(() {
      _polygons.addAll(_buildPolygons());
      _markers.addAll(_buildMarkers());
    });
  }

  void addDrawnFeature(GeoFeature feature, bool isParcel) {
    setState(() {
      if (isParcel) {
        _drawnParcels.add(feature);
      } else {
        _drawnBuildings.add(feature);
      }
      _updateMapOverlays();
    });
  }

  // Função para limpar features desenhadas (chamada pelo componente pai)
  void clearDrawnFeatures() {
    setState(() {
      _drawnParcels.clear();
      _drawnBuildings.clear();
      _updateMapOverlays();
    });
  }

  Set<Polygon> _buildPolygons() {
    final polygons = <Polygon>{};
    
    // Adicionar polígonos de features carregadas (parcelas e edifícios)
    _addFeaturesToPolygons(polygons, widget.parcels, true);
    _addFeaturesToPolygons(polygons, widget.buildings, false);

    // Adicionar polígonos desenhados manualmente
    _addFeaturesToPolygons(polygons, _drawnParcels, true, isDrawn: true);
    _addFeaturesToPolygons(polygons, _drawnBuildings, false, isDrawn: true);
    
    // Polígono sendo desenhado (se houver pontos)
    if (widget.drawnPolygon != null && widget.drawnPolygon!.isNotEmpty && widget.isDrawingMode) {
      polygons.add(
        Polygon(
          polygonId: const PolygonId('drawing_polygon'),
          points: widget.drawnPolygon!,
          strokeWidth: 4,
          strokeColor: widget.currentDrawingState == DrawingState.drawingParcel ? Colors.green : Colors.red,
          fillColor: (widget.currentDrawingState == DrawingState.drawingParcel ? Colors.green : Colors.red).withOpacity(0.3),
        ),
      );
    }
    
    return polygons;
  }

  void _addFeaturesToPolygons(Set<Polygon> polygons, List<GeoFeature> features, bool isParcel, {bool isDrawn = false}) {
    for (final feature in features) {
      final points = _convertGeoPointsToLatLng(feature);
      if (points.length < 3) continue;

      final isUserDrawn = isDrawn || feature.id.startsWith('Drawn_');
      final idPrefix = isParcel ? 'parcel' : 'building';
      final color = isParcel ? Colors.green : Colors.red;
      final drawnColor = isParcel ? Colors.blue : Colors.orange;

      polygons.add(
        Polygon(
          polygonId: PolygonId('${idPrefix}_${feature.id}'),
          points: points,
          strokeWidth: isUserDrawn ? 3 : 2,
          strokeColor: isUserDrawn ? drawnColor : color,
          fillColor: (isUserDrawn ? drawnColor : color).withOpacity(isUserDrawn ? 0.3 : 0.2),
          consumeTapEvents: true,
          onTap: () {
            if (isUserDrawn) {
              _handleDrawnFeatureTap(feature);
            } else {
              widget.onFeatureTap?.call(feature);
            }
          },
        ),
      );
    }
  }

  void _handleDrawnFeatureTap(GeoFeature feature) {
    widget.onFeatureTap?.call(feature);
  }

  List<LatLng> _convertGeoPointsToLatLng(GeoFeature feature) {
    return feature.geometry.toLatLngList();
  }

  void _addParcelMarkerToMap(GeoFeature parcel, int index) {
    final area = parcel.properties.area;
    if (area > 100) {
      final centroid = GeoUtils.getCentroid(parcel.geometry);
      final marker = Marker(
        markerId: MarkerId('parcel_marker_$index'),
        position: centroid,
        icon: _parcelMarkerIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Parcela ${parcel.properties.parcelNumber ?? 'N/A'}',
          snippet: 'Área: ${area.toStringAsFixed(0)} m²',
        ),
        onTap: () => widget.onFeatureTap?.call(parcel),
        anchor: const Offset(0.5, 0.5),
      );
      _markers.add(marker);
    }
  }

  void _addBuildingMarkerToMap(GeoFeature building, int index) {
    final centroid = GeoUtils.getCentroid(building.geometry);
    final marker = Marker(
      markerId: MarkerId('building_marker_$index'),
      position: centroid,
      icon: _buildingMarkerIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: InfoWindow(
        title: 'Edifício ${building.id}',
        snippet: 'Tipo: ${building.properties.buildingType ?? 'N/A'}',
      ),
      onTap: () => widget.onFeatureTap?.call(building),
      anchor: const Offset(0.5, 0.5),
    );
    _markers.add(marker);
  }

  Set<Marker> _buildMarkers() {
    final markers = <Marker>{};
    
    markers.addAll(widget.drawingMarkers);

    // Adicionar marcadores de features carregadas (já feito em _addParcelMarkerToMap e _addBuildingMarkerToMap)
    markers.addAll(_markers);
    
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          mapType: MapType.hybrid,
          initialCameraPosition: CameraPosition(
            target: _currentCenter!,
            zoom: 16,
          ),
          onMapCreated: (GoogleMapController controller) {
            _mapController = controller;
          },
          onTap: widget.isDrawingMode ? widget.onMapTap : null,
          polygons: _polygons,
          markers: _markers,
          polylines: widget.drawingPolylines,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          
          zoomControlsEnabled: true,
        ),
        if (widget.isLoading)
          MapLoadingWidget(
          ),
      ],
    );
  }
}
