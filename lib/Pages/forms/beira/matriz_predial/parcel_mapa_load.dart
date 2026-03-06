import 'package:chokwe_forms/Models/beira/building_characteristics.dart';
import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:chokwe_forms/Pages/forms/beira/matriz_predial/base_form.dart';
import 'package:chokwe_forms/Pages/forms/beira/matriz_predial/property_evaluation_page.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/AlertDialog/custom.dart';
import 'package:chokwe_forms/components/widget/drawing_panel.dart';
import 'package:chokwe_forms/components/widget/feature_details_sheet.dart';
import 'package:chokwe_forms/components/widget/map_loading_widget.dart';
import 'package:chokwe_forms/components/widget/map_widget.dart';
import 'package:chokwe_forms/utils/geo_utils.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';

class MapDataMatrizPredialBeira extends StatefulWidget {
  @override
  _MapDataMatrizPredialBeiraState createState() => _MapDataMatrizPredialBeiraState();
}

class _MapDataMatrizPredialBeiraState extends State<MapDataMatrizPredialBeira> {
  final List<GeoFeature> _parcels = [];
  final List<GeoFeature> _buildings = [];
  final List<LatLng> _drawnPolygon = [];


  Set<Marker> _drawingMarkers = {};
Set<Polyline> _drawingPolylines = {};
GeoFeature? _currentDrawingParcel;
final Uuid _uuid = const Uuid();
  
  bool _isLoading = false;
  bool _isDrawingMode = false;
  bool _isDrawingParcel = true;
  GeoFeature? _selectedFeature;
  List<GeoFeature> _buildingsInSelectedParcel = [];
  String? _validationError;
  BuildingCharacteristics? geoPropertiesCharactiristic;

  int _totalFeaturesToLoad = 0;
  int _loadedFeaturesCount = 0;
  bool _isProcessingData = false;

  LatLng? initialPointCenter;

  bool _hasDrawnParcel = false;
bool _hasDrawnBuildingInCurrentParcel = false;
GeoFeature? _lastDrawnParcel;
 DrawingState _drawingState = DrawingState.initial;
   GeoFeature? _drawnParcel;
  GeoFeature? _drawnBuilding;

  List<GeoFeature> _buildingsInParcel = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

   trackLocation() async {
    var permission = await LocationConf().verifyPermission();
    if (permission == StatusConstants().locationPermissionEnabled) {
      var requestPermission = await LocationConf().requestPermission();
      if (requestPermission == StatusConstants().locationPermissionAccept) {
        Position position = await LocationServices().determinePosition();
        setState(() {
          initialPointCenter = LatLng(position.latitude, position.longitude);
        });
      } else {
        showAlertInfo();
      }
      // Position position =  await LocationServices().determinePosition();
      // print("Get position $position");
    } else {
      await showErrorAlert();
    }
  }

  showAlertInfo() {
    CustomAlertDialog().customWarning(
      context,
      StatusConstants().googleLocationServiceNeeded,
      () => trackLocation(),
    );
  }

  showErrorAlert() async {
    CustomAlertDialog().customError(
      context,
      'Please enable google location service',
      () => SystemServices().closeAplicattion().then((value) => null),
    );
  }

void _toggleDrawingMode() {
    setState(() {
      _isDrawingMode = !_isDrawingMode;
      if (_isDrawingMode) {
        // Inicia o desenho da Parcela
        _drawingState = DrawingState.drawingParcel;
        _drawnPolygon.clear();
        _drawnParcel = null;
        _drawnBuilding = null;
      } else {
        _drawingState = DrawingState.initial;
        _drawnPolygon.clear();
      }
    });
  }


  void _addManualPoint(LatLng point) {
    if (_drawingState == DrawingState.drawingParcel || _drawingState == DrawingState.drawingBuilding) {
      setState(() {
        _drawnPolygon.add(point);
      });
    }
  }

  void _undoLastPoint() {
    if (_drawnPolygon.isNotEmpty) {
      setState(() {
        _drawnPolygon.removeLast();
      });
    }
  }

  void _clearDrawing() {
    setState(() {
      _drawnPolygon.clear();
      _drawnParcel = null;
      _drawnBuilding = null;
      _drawingState = DrawingState.drawingParcel; // Volta para o início do ciclo
    });
  }

// void _finishDrawing(DrawingState nextState) {
//     if (_drawnPolygon.length < 3) return;

//     final GeoFeature newFeature = _createDrawnFeature(_drawnPolygon);

//     setState(() {
//       if (_drawingState == DrawingState.drawingParcel) {
//         _drawnParcel = newFeature;
//         // _drawingState = DrawingState.parcelFinished;
//         _hasDrawnParcel = true;
//         _drawingState = DrawingState.drawingBuilding;
//         _drawnPolygon.clear(); 
        
//         // _handleFeatureTap(newFeature);

//       } else if (_drawingState == DrawingState.drawingBuilding) {
//         _drawnBuilding = newFeature;
//         _buildings.add(newFeature);
//         _hasDrawnBuildingInCurrentParcel = true;
//         _drawingState = DrawingState.finished;
//         _drawnPolygon.clear(); 
        
//         _handleFeatureTap(newFeature);
//         _isDrawingMode = false;
//         _drawingState = DrawingState.initial;
//       }
//     });
//   }

void _finishDrawing() { 
    if (_drawnPolygon.length < 3) return;
    if (_drawnPolygon.first != _drawnPolygon.last) {
      _drawnPolygon.add(_drawnPolygon.first);
    }

    final GeoFeature newFeature = _createDrawnFeature(_drawnPolygon);

    setState(() {
      if (_drawingState == DrawingState.drawingParcel) {
        _drawnParcel = newFeature;
        _parcels.add(newFeature);
        _lastDrawnParcel = newFeature;
        _hasDrawnParcel = true;

        _drawingState = DrawingState.drawingBuilding;
        _drawnPolygon.clear(); 
        

      } else if (_drawingState == DrawingState.drawingBuilding) {
        // 3. Finaliza o desenho do Edifício
        _drawnBuilding = newFeature;
        _buildings.add(newFeature);
        _hasDrawnBuildingInCurrentParcel = true;
        
        // 4. Mudar para estado final
        _drawingState = DrawingState.finished;
        _drawnPolygon.clear(); // Limpa os pontos após finalizar
        
        // 5. Ativa o _onFeatureTap com o **EDIFÍCIO** desenhado
        _handleFeatureTap(newFeature); // newFeature AGORA é o Edifício

        // 6. Finaliza o modo de desenho
        _isDrawingMode = false;
        _drawingState = DrawingState.initial;
        
      }
    });
  }

  // Função auxiliar para criar o GeoFeature a partir dos pontos desenhados
  GeoFeature _createDrawnFeature(List<LatLng> points) {
    final isParcel = _drawingState == DrawingState.drawingParcel;
    final id = 'Drawn_${isParcel ? 'Parcel' : 'Building'}_${_uuid.v4()}';
    
    // Converte List<LatLng> para o formato GeoJSON [longitude, latitude]
    final List<List<double>> geoJsonCoords = points.map((p) => [p.longitude, p.latitude]).toList();
    
    // Calcula a área (usando a função de cálculo de área do DrawingPanel)
    // Assumindo que a função _calculatePolygonArea está disponível ou em GeoUtils
    final double area = GeoUtils.calculatePolygonArea(points); 

    // Cria a geometria
    final geometry = GeoGeometry(
      type: 'Polygon',
      coordinates: [], // Não usado para Polygon
      polygonCoordinates: [geoJsonCoords], // Formato GeoJSON para Polygon
    );

    // Cria as propriedades, preenchendo o mínimo necessário e o resto como null/vazio
    final properties = GeoProperties(
      area: area,
      // Campos específicos para Parcela
      parcelNumber: isParcel ? id : null,
      parcelPart: isParcel ? 'MANUAL' : null,
      // Campos específicos para Edifício
      userId: isParcel ? null : 'user_drawn', // Marcador para Edifício desenhado
      buildingType: isParcel ? null : 1, // Exemplo de valor padrão
      status: 1, // Exemplo de valor padrão
      validOn: DateTime.now().toIso8601String(),
      // O resto fica null
    );

    return GeoFeature(
      id: id,
      type: 'Feature',
      geometry: geometry,
      bbox: [], // Pode ser calculado se necessário
      properties: properties,
    );
  }

  // --- Métodos de Interação com o Mapa ---

  void _handleFeatureTap(GeoFeature feature) {
    setState(() {
      _selectedFeature = feature;
      _buildingsInParcel = []; // Lógica para encontrar edifícios dentro da parcela (se for uma parcela)
      
      // Se for uma parcela desenhada, o edifício desenhado é o "edifício dentro"
      if (feature.properties.isParcel && feature.id.startsWith('Drawn_') && _drawnBuilding != null) {
        _buildingsInParcel.add(_drawnBuilding!);
      }
      
      // Se for um edifício desenhado, ele é o próprio edifício
      if (feature.properties.isBuilding && feature.id.startsWith('Drawn_')) {
        // Não precisa de lógica extra, pois o FeatureDetailsSheet lida com o edifício
      }
      
      // Lógica para features carregadas automaticamente:
      // if (feature.properties.isParcel && !feature.id.startsWith('Drawn_')) {
      //   _buildingsInParcel = _loadedBuildings.where((b) => b.properties.parcelNumber == feature.properties.parcelNumber).toList();
      // }
    });

    // Exibir o BottomSheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return FeatureDetailsSheet(
          feature: feature,
          buildingsInParcel: _buildingsInParcel,
          onNext: () {
            // Lógica para avançar para a próxima página
            Navigator.pop(context);
            // ...
          },
          onClose: () {
            setState(() {
              _selectedFeature = null;
            });
            Navigator.pop(context);
          },
          onLoadCaharcteristic: (p) {
            // Lógica para carregar características
          },
        );
      },
    );
  }

  Future<void> _loadInitialData() async {
  setState(() {
    _isLoading = true;
    _isProcessingData = true;
    _loadedFeaturesCount = 0;
  });

  try {
    await trackLocation();
    final response = await GenericRequest().getNearbyFeatures(initialPointCenter!.latitude, initialPointCenter!.longitude);
    // final response = await GenericRequest().getNearbyFeatures(-19.831329564214855, 34.861873615913154);
    
    setState(() {
      _totalFeaturesToLoad = response.parcels.features.length + response.buildings.features.length;
    });

    for (final parcel in response.parcels.features) {
      _parcels.add(parcel);
      setState(() {
        _loadedFeaturesCount++;
      });
      await Future.delayed(Duration(milliseconds: 10));
    }

    for (final building in response.buildings.features) {
      _buildings.add(building);
      setState(() {
        _loadedFeaturesCount++;
      });
      await Future.delayed(Duration(milliseconds: 10));
    }

  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Erro ao carregar dados: $e'),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    setState(() {
      _isLoading = false;
      _isProcessingData = false;
      _loadedFeaturesCount = 0;
      _totalFeaturesToLoad = 0;
    });
  }
}

  void _onFeatureTap(GeoFeature feature) {
     if (!mounted) return;
    if (feature.properties.isParcel) {
      final buildingsInParcel = _findBuildingsInParcel(feature);
      
      if (buildingsInParcel.isEmpty) {
        _showValidationDialog(
          'Parcela sem Edifícios',
          'Esta parcela não possui edifícios cadastrados e não pode ser validada.',
        );
        return;
      }
    } else if (feature.properties.isBuilding) {
      bool isInsideParcel = _isBuildingInsideAnyParcel(feature);
      
      if (!isInsideParcel) {
        _showValidationDialog(
          'Edifício sem Parcela',
          'Este edifício não está associado a nenhuma parcela e não pode ser validado.',
        );
        return;
      }
    }

    setState(() {
      _selectedFeature = feature;
      _validationError = null;
      if (feature.properties.isParcel) {
        _buildingsInSelectedParcel = _findBuildingsInParcel(feature);
        print('Buildings in parcel: ${_buildingsInSelectedParcel.length}');
          _buildingsInSelectedParcel.forEach((building) {
          print('Building ID: ${building.id.toString().substring(0, 8)}');
        });
      } else {
        // _buildingsInSelectedParcel = [feature];
      }
    });
  }

  List<GeoFeature> _findBuildingsInParcel(GeoFeature parcel) {
    final buildingsInParcel = <GeoFeature>[];
    final seenBuildingIds = <String>{};

    for (final building in _buildings) {
      if (seenBuildingIds.contains(building.id)) {
        continue; 
      }

      try {
        if (GeoUtils.isBuildingInsideParcel(building, parcel)) {
         print("Verify building ${building.id}");

          buildingsInParcel.add(building);
          seenBuildingIds.add(building.id);
        }
      } catch (e) {
        print('Error checking building ${building.id} in parcel: $e');
      }
    }

    return buildingsInParcel;
  }

  bool _isBuildingInsideAnyParcel(GeoFeature building) {
    for (final parcel in _parcels) {
      try {
        if (GeoUtils.isBuildingInsideParcel(building, parcel)) {
          return true;
        }
      } catch (e) {
        print('Error checking building in parcel: $e');
      }
    }
    return false;
  }

  void _showValidationDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 12),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Fechar', style: TextStyle(color: Colors.blue)),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _clearSelection() {
    setState(() {
      _selectedFeature = null;
      _buildingsInSelectedParcel = [];
      _validationError = null;
    });
  }

  void _onMapTap(LatLng point) {
     if (!mounted) return;
    if (_isDrawingMode) {
      setState(() {
        // _drawnPolygon.add(point);
         _addDrawingPoint(point);
      });
    } else {
      _clearSelection();
    }
  }

// void _addDrawingPoint(LatLng point) {
//   if (!mounted) return;
  
//   if (!_isDrawingParcel && _lastDrawnParcel != null) {
//     bool isValidPoint = _isPointInsideDrawnParcel(point);
//     if (!isValidPoint) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Edifício deve ser desenhado dentro da sua parcela'),
//             backgroundColor: Colors.red,
//             duration: Duration(seconds: 2),
//           ),
//         );
//       }
//       return;
//     }
//   }

//   setState(() {
//     _drawnPolygon.add(point);
//     _updateDrawingMarkers();
//     _updateDrawingPolylines();
//   });
// }

void _addDrawingPoint(LatLng point) {
  if (!mounted) return;
  
  // CORREÇÃO: Usar _drawingState em vez de _isDrawingParcel
  if (_drawingState == DrawingState.drawingBuilding && _lastDrawnParcel != null) {
    bool isValidPoint = _isPointInsideDrawnParcel(point);
    if (!isValidPoint) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Edifício deve ser desenhado dentro da sua parcela'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }
  }

  setState(() {
    _drawnPolygon.add(point);
    _updateDrawingMarkers();
    _updateDrawingPolylines();
  });
}

bool _isPointInsideDrawnParcel(LatLng point) {
  if (_lastDrawnParcel == null) return false;
  
  try {
    final parcelPoints = _convertGeoPointsToLatLng(_lastDrawnParcel!);
    return _isPointInPolygon(point, parcelPoints);
  } catch (e) {
    print('Error checking point in drawn parcel: $e');
    return false;
  }
}


List<LatLng> _convertGeoPointsToLatLng(GeoFeature feature) {
  try {
    if (feature.geometry.polygonCoordinates.isNotEmpty) {
      return _extractLatLngFromPolygonCoordinates(feature.geometry.polygonCoordinates);
    }
    
    if (feature.geometry.coordinates.isNotEmpty) {
      return _extractLatLngFromCoordinates(feature.geometry.coordinates);
    }
  } catch (e) {
    print('Error converting geo points for feature ${feature.id}: $e');
    print('Geometry type: ${feature.geometry.type}');
    print('Coordinates: ${feature.geometry.coordinates}');
    print('Polygon coordinates: ${feature.geometry.polygonCoordinates}');
  }
  
  return [];
}

List<LatLng> _extractLatLngFromPolygonCoordinates(List<List<List<dynamic>>> polygonCoords) {
  final List<LatLng> points = [];
  
  for (final ring in polygonCoords) {
    for (final coord in ring) {
      if (coord.length >= 2) {
        final lat = _parseCoordinate(coord[1]);
        final lng = _parseCoordinate(coord[0]);
        points.add(LatLng(lat, lng));
      }
    }
    break;
  }
  
  return points;
}

List<LatLng> _extractLatLngFromCoordinates(List<dynamic> coordinates) {
  final List<LatLng> points = [];
  
  void processCoordinate(dynamic coord) {
    if (coord is List) {
      if (coord.isNotEmpty && coord[0] is List) {
        for (final subCoord in coord) {
          processCoordinate(subCoord);
        }
      } else if (coord.length >= 2) {
        final lng = _parseCoordinate(coord[0]);
        final lat = _parseCoordinate(coord[1]);
        points.add(LatLng(lat, lng));
      }
    }
  }
  
  processCoordinate(coordinates);
  return points;
}

double _parseCoordinate(dynamic value) {
  if (value == null) return 0.0;
  
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  
  return 0.0;
}


  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    if (polygon.length < 3) return false;

    int intersectCount = 0;
    for (int i = 0; i < polygon.length; i++) {
      LatLng p1 = polygon[i];
      LatLng p2 = polygon[(i + 1) % polygon.length];

      if (((p1.latitude > point.latitude) != (p2.latitude > point.latitude)) &&
          (point.longitude <
              (p2.longitude - p1.longitude) *
                      (point.latitude - p1.latitude) /
                      (p2.latitude - p1.latitude) +
                  p1.longitude)) {
        intersectCount++;
      }
    }

    return intersectCount % 2 == 1;
  }


void _updateDrawingMarkers() {
  _drawingMarkers.clear();
  
  for (int i = 0; i < _drawnPolygon.length; i++) {
    _drawingMarkers.add(
      Marker(
        markerId: MarkerId('drawing_point_$i'),
        position: _drawnPolygon[i],
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(title: 'Ponto ${i + 1}'),
      ),
    );
  }
}

void _updateDrawingPolylines() {
  _drawingPolylines.clear();
  
  if (_drawnPolygon.length > 1) {
    _drawingPolylines.add(
      Polyline(
        polylineId: PolylineId('drawing_line'),
        points: _drawnPolygon,
        color: Colors.blue,
        width: 3,
      ),
    );
  }
}


void _deleteDrawnFeatures() {
  setState(() {
    _parcels.removeWhere((feature) => feature.id.startsWith('drawn_'));
    _buildings.removeWhere((feature) => feature.id.startsWith('drawn_'));
    _hasDrawnParcel = false;
    _hasDrawnBuildingInCurrentParcel = false;
    _lastDrawnParcel = null;
  });
  
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Elementos desenhados removidos'),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 2),
      ),
    );
  }
}

void _onDrawnFeatureTap(String featureId, bool isParcel) {
   if (!mounted) return;
  final feature = (isParcel ? _parcels : _buildings)
      .firstWhere((f) => f.id == featureId, orElse: () => null as GeoFeature);
  
  if (feature != null) {
    _onFeatureTap(feature);
  }
}


  void _onNext() {
  if (_selectedFeature == null) return;

  if (_selectedFeature!.properties.isParcel) {
    if (_buildingsInSelectedParcel.length != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selecione uma parcela com exatamente 1 edifício para avançar'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }
  }

  final result = _prepareGeoData();
  
  final buildingToEvaluate = _selectedFeature!.properties.isParcel 
      ? _buildingsInSelectedParcel.first 
      : _selectedFeature!;

  if (geoPropertiesCharactiristic?.qualityFactorLabel.isNotEmpty == true) {
    _goDirectlyToBaseForm(result, buildingToEvaluate);
  } else {
    _goToPropertyEvaluation(result, buildingToEvaluate);
  }
}

void _goDirectlyToBaseForm(Map<String, dynamic> geoData, GeoFeature building) {
  GeoFeature? parcelForBuilding;
  if (_selectedFeature!.properties.isBuilding) {
    parcelForBuilding = _findParcelForBuilding(building);
  } else if (_selectedFeature!.properties.isParcel) {
    parcelForBuilding = _selectedFeature!;
  }
  
  final buildingData = _prepareBuildingCharacteristics(building);
  
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => BaseFormMatrizPredial(
        initialCenter: initialPointCenter,
        geoData: geoData,
        evaluationData: buildingData,
        selectedFeature: building,
        selectedFeatureParcel: parcelForBuilding,
        hasBuildingCharacteristics: true,
      ),
    ),
  );
}

void _goToPropertyEvaluation(Map<String, dynamic> geoData, GeoFeature building) {
  GeoFeature? parcelForBuilding;
  if (_selectedFeature!.properties.isBuilding) {
    parcelForBuilding = _findParcelForBuilding(building);
  } else if (_selectedFeature!.properties.isParcel) {
    parcelForBuilding = _selectedFeature!;
  }
  
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => PropertyEvaluationPage(
        initialCenter: initialPointCenter,
        geoData: geoData,
        selectedFeature: building,
        selectedFeatureParcel: parcelForBuilding,
      ),
    ),
  );
}

GeoFeature? _findParcelForBuilding(GeoFeature building) {
  for (final parcel in _parcels) {
    try {
      if (GeoUtils.isBuildingInsideParcel(building, parcel)) {
        return parcel;
      }
    } catch (e) {
      print('Error finding parcel for building: $e');
    }
  }
  return null;
}

Map<String, dynamic> _prepareBuildingCharacteristics(GeoFeature building) {
  return {
    'building_characteristics': {
      'quality_factor_label': geoPropertiesCharactiristic?.qualityFactorLabel,
      'quality_factor': geoPropertiesCharactiristic?.qualityFactor,
      'construction_year': geoPropertiesCharactiristic?.constructionYear,
      'age_factor': geoPropertiesCharactiristic?.ageFactor,
      'building_type': geoPropertiesCharactiristic?.buildingType,
      'status': geoPropertiesCharactiristic?.status,
    },
    'is_from_api': true,
  };
}

Map<String, dynamic> _prepareGeoData() {
  GeoFeature? selectedParcel;
  GeoFeature? selectedBuilding;
  
  if (_selectedFeature!.properties.isBuilding) {
    selectedBuilding = _selectedFeature!;
    selectedParcel = _findParcelForBuilding(selectedBuilding);
  } else if (_selectedFeature!.properties.isParcel) {
    selectedParcel = _selectedFeature!;
    if (_buildingsInSelectedParcel.length == 1) {
      selectedBuilding = _buildingsInSelectedParcel.first;
    }
  }
  
  return {
    'parcels': FeatureCollection(
      type: 'FeatureCollection',
      features: selectedParcel != null ? [selectedParcel] : [],
    ).toJson(),
    'geojson_building': FeatureCollection(
      type: 'FeatureCollection',
      features: selectedBuilding != null ? [selectedBuilding] : [],
    ).toJson(),
    'is_from_drawing': _isDrawingMode,
    'selected_building_id': selectedBuilding?.id,
    'selected_parcel_id': selectedParcel?.id,
    'selected_parcel_data': selectedParcel?.toJson(),
    "building_characteristcs":geoPropertiesCharactiristic
  };
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa de Parcelas e Edifícios'),
        actions: [
          if (_hasDrawnParcel)
      IconButton(
        icon: Icon(Icons.delete, color: Colors.red),
        onPressed: _deleteDrawnFeatures,
        tooltip: 'Remover elementos desenhados',
      ),
          IconButton(
            icon: Icon(_isDrawingMode ? Icons.stop : Icons.edit),
            onPressed: _toggleDrawingMode,
            tooltip: _isDrawingMode ? 'Sair do modo desenho' : 'Modo desenho',
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadInitialData,
            tooltip: 'Recarregar dados',
          ),
        ],
      ),
      body: Stack(
        children: [
          if (!_isLoading)
          // MapWidget(
          //   parcels: _parcels,
          //   buildings: _buildings,
          //   onFeatureTap: _onFeatureTap,
          //   isDrawingMode: _isDrawingMode,
          //   drawnPolygon: _drawnPolygon,
          //   onMapTap: _onMapTap,
          //   isLoading: _isProcessingData,
          //   loadedFeatures: _loadedFeaturesCount,
          //   totalFeatures: _totalFeaturesToLoad,
          //   initialCenter: initialPointCenter,
          // ),
          MapWidget(
            parcels: _parcels,
            buildings: _buildings,
            onFeatureTap: _onFeatureTap,
            isDrawingMode: _isDrawingMode,
            drawnPolygon: _drawnPolygon,
            drawingMarkers: _drawingMarkers,
            drawingPolylines: _drawingPolylines,
            onMapTap: _onMapTap,
            isLoading: _isProcessingData,
            loadedFeatures: _loadedFeaturesCount,
            totalFeatures: _totalFeaturesToLoad,
            initialCenter: initialPointCenter,
            onDrawnFeatureTap: _onDrawnFeatureTap,
          ),
          if (_isLoading)
            Center(child: const MapLoadingWidget()),
          if (_selectedFeature != null)
            FeatureDetailsSheet(
              
              feature: _selectedFeature!,
              buildingsInParcel: _buildingsInSelectedParcel,
              onNext: _onNext,
              onClose: _clearSelection,
              onLoadCaharcteristic: (BuildingCharacteristics p) {
                setState(() {
                  print("Selected data $p");
                  geoPropertiesCharactiristic = p;
                });
              }
            ),
          if (_isDrawingMode)
            DraggableScrollableSheet(
              initialChildSize: 0.5, 
              minChildSize: 0.3,
              maxChildSize: 0.7, 
              builder: (context, scrollController) {
                return DrawingPanel(
                  currentDrawingState: _drawingState, 
                  currentPolygon: _drawnPolygon,
                  onAddPoint: _addManualPoint,
                  onUndo: _undoLastPoint,
                  onFinish: _finishDrawing,
                  onClear: _clearDrawing,
                  onClose: _toggleDrawingMode, 
                  scrollController: scrollController,
                );
              },
            ),
        ],
      ),
      // floatingActionButton: _isDrawingMode
      //     ? FloatingActionButton(
      //         onPressed: () {
      //           setState(() {
      //             _isDrawingParcel = !_isDrawingParcel;
      //           });
      //         },
      //         child: Icon(_isDrawingParcel ? Icons.landscape : Icons.home),
      //         tooltip: _isDrawingParcel ? 'Desenhar Parcela' : 'Desenhar Edifício',
      //       )
      //     : null,
    );
  }
}