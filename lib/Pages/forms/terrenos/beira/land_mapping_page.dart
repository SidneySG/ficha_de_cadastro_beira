import 'dart:math';
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/AlertDialog/custom.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ionicons/ionicons.dart';
import 'package:path_provider/path_provider.dart';

class LandMappingPage extends StatefulWidget {
  final bool isNotWasteland;
  // List<List<dynamic>> no formato [[lon, lat], [lon, lat], ...]
  final List<List<List<dynamic>>> initialLocationList; 
  final List<List<List<dynamic>>> initialBuildingList;
  final LatLng initialCameraPosition;

  const LandMappingPage({
    super.key,
    required this.isNotWasteland,
    required this.initialLocationList,
    required this.initialBuildingList,
    required this.initialCameraPosition,
  });

  @override
  State<LandMappingPage> createState() => _LandMappingPageState();
}

class _LandMappingPageState extends State<LandMappingPage> {
  GoogleMapController? mapController;
  Set<Circle> circles = {}; 
  Set<Polygon> polygons = {};

  List<LatLng> currentDrawingPoints = []; 
  
  List<List<LatLng>> landPolygons = [];
  List<List<LatLng>> buildingPolygons = []; 

  bool isDrawingLand = true; 
  bool isDrawingBuilding = false;
  bool isMapReady = false;
  bool isDrawing = false;
  bool isControlsExpanded = true;
  bool currentLocationLoading = false;
  
  double areaTerreno = 0.0;
  double areaConstruida = 0.0;

  double locationLat = 0;
  double locationLog = 0;

  // Use apenas UMA posição inicial
  late CameraPosition _kInitialPosition;

  final Completer<GoogleMapController> _controllerCompleter = Completer();

  @override
  void initState() {
    super.initState();
    
    // Inicializa a posição da câmera UMA ÚNICA VEZ
    _initializeCameraPosition();
    _initializePolygons();
    trackLocation();
  }

  void _initializeCameraPosition() {
    // Verifica se a posição inicial do widget é válida
    if (widget.initialCameraPosition.latitude != 0 && 
        widget.initialCameraPosition.longitude != 0) {
      _kInitialPosition = CameraPosition(
        target: widget.initialCameraPosition,
        zoom: 18.0,
      );
    } else {
      // Usa posição padrão
      _kInitialPosition = CameraPosition(
        target: LatLng(-25.9692, 32.5732),
        zoom: 18.0,
      );
    }
  }

  trackLocation() async {
    setState(() {
      currentLocationLoading = true;
    });
    
    var permission = await LocationConf().verifyPermission();
    if (permission == StatusConstants().locationPermissionEnabled) {
      var requestPermission = await LocationConf().requestPermission();
      if (requestPermission == StatusConstants().locationPermissionAccept) {
        Position position = await LocationServices().determinePosition();
        
        // Só atualiza se a posição atual for inválida
        if (_kInitialPosition.target.latitude == 0 && 
            _kInitialPosition.target.longitude == 0) {
          setState(() {
            locationLat = position.latitude;
            locationLog = position.longitude;
            _kInitialPosition = CameraPosition(
              target: LatLng(locationLat, locationLog),
              zoom: 18.0,
            );
          });
        }
      } else {
        showAlertInfo();
      }
    } else {
      await showErrorAlert();
    }
    
    setState(() {
      currentLocationLoading = false;
    });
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

  void _initializePolygons() {
    // Inicializa Terreno
    if (widget.initialLocationList.isNotEmpty) {
      landPolygons = widget.initialLocationList
          .map((list) => list.map((coords) => LatLng(coords[1], coords[0])).toList())
          .toList();
    }
    // Inicializa Construção (se for o caso)
    if (widget.isNotWasteland && widget.initialBuildingList.isNotEmpty) {
      buildingPolygons = widget.initialBuildingList
          .map((list) => list.map((coords) => LatLng(coords[1], coords[0])).toList())
          .toList();
    }
    _updatePolygons();
    _calculateAreas();
  }

  void _onMapCreated(GoogleMapController controller) {
    if (!_controllerCompleter.isCompleted) {
      _controllerCompleter.complete(controller);
    }
    mapController = controller;
    
    setState(() {
      isMapReady = true;
    });

    // Pequeno delay antes de iniciar o desenho
    Future.delayed(Duration(milliseconds: 300), () {
      _startDrawing(true);
    });
  }

  void _handleMapTap(LatLng point) {
    if (!isDrawing) {
      showSnackBar(CustomSnackBar().infoSnackBar("Pressione **Novo Terreno** ou **Novo Edifício** para começar a desenhar."));
      return;
    }

    setState(() {
      if (isDrawingLand) {
        currentDrawingPoints.add(point);
        _addCircle(point, Colors.red);

        if (currentDrawingPoints.length > 3 && _isSelfIntersecting(currentDrawingPoints)) {
          showSnackBar(CustomSnackBar().errorSnackBar("As linhas de demarcação do terreno não podem se cruzar."));
          currentDrawingPoints.removeLast();
          circles.removeWhere((circle) => circle.circleId.value == point.toString());
        }
      } else if (isDrawingBuilding) {
        if (landPolygons.isEmpty) {
          showSnackBar(CustomSnackBar().errorSnackBar("Demarque o **Terreno** primeiro."));
          return;
        }
        if (!_isPointInsideLand(point)) {
          showSnackBar(CustomSnackBar().errorSnackBar("O ponto do edifício deve estar dentro da área do terreno demarcado."));
          return;
        }

        currentDrawingPoints.add(point);
        _addCircle(point, Colors.blue);

        if (currentDrawingPoints.length > 3 && _isSelfIntersecting(currentDrawingPoints)) {
          showSnackBar(CustomSnackBar().errorSnackBar("As linhas de demarcação do edifício não podem se cruzar."));
          currentDrawingPoints.removeLast();
          circles.removeWhere((circle) => circle.circleId.value == point.toString());
        }
      }
      _updatePolygons();
    });
  }

  void _addCircle(LatLng point, Color color) {
    circles.add(Circle(
      circleId: CircleId(point.toString()),
      center: point,
      radius: 1.0, 
      fillColor: color.withOpacity(0.8),
      strokeColor: Colors.white,
      strokeWidth: 1,
    ));
  }
  
  // Função para adicionar ponto manualmente
  void _addPointManually(BuildContext context) {
    if (!isDrawing) {
      showSnackBar(CustomSnackBar().infoSnackBar("Pressione **Novo Terreno** ou **Novo Edifício** para começar a desenhar."));
      return;
    }

    TextEditingController latController = TextEditingController();
    TextEditingController lonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Adicionar Ponto Manualmente"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: latController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Latitude (Ex: -25.9692)'),
            ),
            TextField(
              controller: lonController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Longitude (Ex: 32.5732)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () {
              double? lat = double.tryParse(latController.text.replaceAll(',', '.'));
              double? lon = double.tryParse(lonController.text.replaceAll(',', '.'));

              if (lat != null && lon != null) {
                LatLng point = LatLng(lat, lon);
                _handleMapTap(point);
                Navigator.pop(context);
                // Move a camera para o ponto adicionado
                mapController?.animateCamera(CameraUpdate.newLatLng(point));
              } else {
                showSnackBar(CustomSnackBar().errorSnackBar("Coordenadas inválidas."));
              }
            },
            child: Text("Adicionar"),
          ),
        ],
      ),
    );
  }

  // Implementação da Validação de Não-cruzamento
  int _orientation(LatLng p, LatLng q, LatLng r) {
    double val = (q.longitude - p.longitude) * (r.latitude - q.latitude) -
        (q.latitude - p.latitude) * (r.longitude - q.longitude);
    if (val == 0) return 0;
    return (val > 0) ? 1 : 2; 
  }

  bool _onSegment(LatLng p, LatLng q, LatLng r) {
    return (q.latitude <= max(p.latitude, r.latitude) &&
        q.latitude >= min(p.latitude, r.latitude) &&
        q.longitude <= max(p.longitude, r.longitude) &&
        q.longitude >= min(p.longitude, r.longitude));
  }

  bool _doIntersect(LatLng p1, LatLng q1, LatLng p2, LatLng q2) {
    int o1 = _orientation(p1, q1, p2);
    int o2 = _orientation(p1, q1, q2);
    int o3 = _orientation(p2, q2, p1);
    int o4 = _orientation(p2, q2, q1);

    if (o1 != 0 && o2 != 0 && o3 != 0 && o4 != 0 && o1 != o2 && o3 != o4) {
      return true;
    }

    if (o1 == 0 && _onSegment(p1, p2, q1)) return true;
    if (o2 == 0 && _onSegment(p1, q2, q1)) return true;
    if (o3 == 0 && _onSegment(p2, p1, q2)) return true;
    if (o4 == 0 && _onSegment(p2, q1, q2)) return true;

    return false;
  }

  bool _isSelfIntersecting(List<LatLng> points) {
    int n = points.length;
    if (n < 4) return false;

    LatLng pNew = points.last;
    LatLng qNew = points[n - 2];

    for (int i = 0; i < n - 3; i++) {
      LatLng pOld = points[i];
      LatLng qOld = points[i + 1];

      if (_doIntersect(pNew, qNew, pOld, qOld)) {
        return true;
      }
    }

    if (n > 4) {
      LatLng pOld = points[n - 3];
      LatLng qOld = points[0];
      if (_doIntersect(pNew, qNew, pOld, qOld)) {
        return true;
      }
    }

    return false;
  }
  
  // Implementação da Validação de Ponto Dentro do Polígono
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

  bool _isPointInsideLand(LatLng point) {
    for (var polygon in landPolygons) {
      if (_isPointInPolygon(point, polygon)) {
        return true;
      }
    }
    return false;
  }
  
  double _calculatePolygonArea(List<LatLng> points) {
    if (points.length < 3) return 0.0;
    
    double area = 0.0;
    const double earthRadius = 6371000;

    for (int i = 0; i < points.length; i++) {
      LatLng p1 = points[i];
      LatLng p2 = points[(i + 1) % points.length];

      double lat1Rad = p1.latitude * (pi / 180);
      double lat2Rad = p2.latitude * (pi / 180);
      double lon1Rad = p1.longitude * (pi / 180);
      double lon2Rad = p2.longitude * (pi / 180);

      area += (lon2Rad - lon1Rad) * (2 + sin(lat1Rad) + sin(lat2Rad));
    }

    area = area * earthRadius * earthRadius / 2;
    return area.abs();
  }

  void _calculateAreas() {
    double totalLandArea = 0.0;
    for (var polygon in landPolygons) {
      totalLandArea += _calculatePolygonArea(polygon);
    }

    double totalBuildingArea = 0.0;
    if (widget.isNotWasteland) {
      for (var polygon in buildingPolygons) {
        totalBuildingArea += _calculatePolygonArea(polygon);
      }
    }

    setState(() {
      areaTerreno = totalLandArea;
      areaConstruida = totalBuildingArea;
    });
  }

  void _updatePolygons() {
    polygons.clear();
    circles.clear();

    Color drawingColor = isDrawingLand ? Colors.red : Colors.blue;
    for (var point in currentDrawingPoints) {
      _addCircle(point, drawingColor);
    }

    if (currentDrawingPoints.length > 1) {
      polygons.add(Polygon(
        polygonId: PolygonId('drawing_polygon'),
        points: currentDrawingPoints,
        strokeWidth: 2,
        strokeColor: drawingColor,
        fillColor: drawingColor.withOpacity(0.3),
      ));
    }

    for (int i = 0; i < landPolygons.length; i++) {
      polygons.add(Polygon(
        polygonId: PolygonId('land_polygon_$i'),
        points: landPolygons[i],
        strokeWidth: 3,
        strokeColor: Colors.green,
        fillColor: Colors.green.withOpacity(0.5),
      ));

      for (var point in landPolygons[i]) {
        _addCircle(point, Colors.green);
      }
    }

    if (widget.isNotWasteland) {
      for (int i = 0; i < buildingPolygons.length; i++) {
        polygons.add(Polygon(
          polygonId: PolygonId('building_polygon_$i'),
          points: buildingPolygons[i],
          strokeWidth: 2,
          strokeColor: Colors.blue,
          fillColor: Colors.blue.withOpacity(0.5),
        ));
        for (var point in buildingPolygons[i]) {
          _addCircle(point, Colors.blue);
        }
      }
    }
  }

  void _startDrawing(bool isLand) {
    if (isDrawing && currentDrawingPoints.isNotEmpty) {
      showSnackBar(CustomSnackBar().errorSnackBar("Conclua o polígono atual antes de começar um novo."));
      return;
    }
    
    if (!isLand && landPolygons.isEmpty) {
      showSnackBar(CustomSnackBar().errorSnackBar("Demarque o **Terreno** primeiro."));
      return;
    }

    setState(() {
      isDrawingLand = isLand;
      isDrawingBuilding = !isLand;
      isDrawing = true;
      currentDrawingPoints.clear();
      circles.clear();
      _updatePolygons();
    });
    String message = isLand 
        ? "Comece a marcar os pontos do **Terreno** no mapa." 
        : "Comece a marcar os pontos do **Edifício** no mapa.";
    showSnackBar(CustomSnackBar().infoSnackBar(message));
  }

  void _finishDrawing() {
    if (currentDrawingPoints.length < 3) {
      showSnackBar(CustomSnackBar().errorSnackBar("Um polígono precisa de pelo menos 3 pontos."));
      setState(() {
        isDrawing = false;
        currentDrawingPoints.clear();
        circles.clear();
        _updatePolygons();
      });
      return;
    }

    setState(() {
      if (isDrawingLand) {
        landPolygons.clear();
        landPolygons.add(List.from(currentDrawingPoints));
        currentDrawingPoints.clear();
        isDrawingLand = false; 
        isDrawingBuilding = widget.isNotWasteland;
        
        String nextStep = widget.isNotWasteland 
            ? "Agora desenhe os Edifícios." 
            : "Desenho de Terreno concluído.";
        showSnackBar(CustomSnackBar().successSnackBar("Polígono do Terreno finalizado. $nextStep"));

      } else if (isDrawingBuilding) {
        buildingPolygons.clear();
        buildingPolygons.add(List.from(currentDrawingPoints));
        showSnackBar(CustomSnackBar().successSnackBar("Polígono do Edifício finalizado."));
      }
      isDrawing = false;
      currentDrawingPoints.clear();
      circles.clear();
      _calculateAreas();
      _updatePolygons();
    });
  }

  void _undoLastPoint() {
    if (currentDrawingPoints.isNotEmpty) {
      setState(() {
        LatLng lastPoint = currentDrawingPoints.removeLast();
        circles.removeWhere((circle) => circle.circleId.value == lastPoint.toString());
        _updatePolygons();
      });
    }
  }

  void _clearPolygons() {
    if (isDrawing) {
      setState(() {
        currentDrawingPoints.clear();
        circles.clear();
        _updatePolygons();
        isDrawing = false;
        showSnackBar(CustomSnackBar().infoSnackBar("Desenho atual cancelado."));
      });
      return;
    }

    if (widget.isNotWasteland && buildingPolygons.isNotEmpty) {
      setState(() {
        buildingPolygons.removeLast();
        _calculateAreas();
        _updatePolygons();
        showSnackBar(CustomSnackBar().infoSnackBar("Último polígono de edifício apagado."));
      });
    } else if (landPolygons.isNotEmpty) {
      setState(() {
        landPolygons.clear();
        buildingPolygons.clear();
        areaTerreno = 0.0;
        areaConstruida = 0.0;
        _calculateAreas();
        _updatePolygons();
        isDrawingLand = true;
        isDrawingBuilding = false;
        showSnackBar(CustomSnackBar().infoSnackBar("Polígonos de terreno e edifício apagados."));
      });
    } else {
      showSnackBar(CustomSnackBar().errorSnackBar("Não há polígonos para apagar."));
    }
  }

  void _saveAndExit() async {
    if (landPolygons.isEmpty || areaTerreno <= 0.0) {
      showSnackBar(CustomSnackBar().errorSnackBar("O polígono do **Terreno** é obrigatório."));
      return;
    }
    
    if (widget.isNotWasteland && (buildingPolygons.isEmpty || areaConstruida <= 0.0)) {
       showSnackBar(CustomSnackBar().errorSnackBar("Terreno não baldio deve ter o polígono da **Área Construída** demarcado."));
      return;
    }

    // Converte os LatLng para o formato de servidor [[lon, lat], ...]
    List<List<dynamic>> finalLandList = landPolygons[0]
        .map((point) => [point.longitude, point.latitude]).toList();
        
    List<List<dynamic>> finalBuildingList = [];
    if (widget.isNotWasteland && buildingPolygons.isNotEmpty) {
       finalBuildingList = buildingPolygons[0]
        .map((point) => [point.longitude, point.latitude]).toList();
    }

    Navigator.pop(context, {
      'land': [finalLandList], // Retorna como lista de listas (para consistência)
      'building': [finalBuildingList],
      'area_terreno': areaTerreno.toStringAsFixed(2),
      'area_construida': areaConstruida.toStringAsFixed(2),
      'map_image_path': null, // Temporariamente desabilitado
    });
  }

  void showSnackBar(SnackBar snackBar) {
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DefaultAppBar.basic(context, "Demarcação - Terreno ${widget.isNotWasteland ? '& Edifício' : ''}"),
      body: currentLocationLoading ? Center(child: LoadingIndicator.simpleLoading(),) : Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: _kInitialPosition,
            mapType: MapType.satellite,
            onTap: _handleMapTap,
            circles: circles,
            polygons: polygons,
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
            zoomControlsEnabled: false, // Desabilita controles padrão para evitar conflitos
          ),
          
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Card(
              elevation: 4,
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      isDrawing 
                        ? (isDrawingLand ? "Modo: Desenhando Terreno" : "Modo: Desenhando Edifício")
                        : "Modo: Inativo",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    trailing: IconButton(
                      icon: Icon(isControlsExpanded ? Ionicons.chevron_up : Ionicons.chevron_down),
                      onPressed: () {
                        setState(() {
                          isControlsExpanded = !isControlsExpanded;
                        });
                      },
                    ),
                  ),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    height: isControlsExpanded ? null : 0.0,
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Wrap(
                          spacing: 8.0,
                          runSpacing: 4.0,
                          children: [
                            // Botão Novo Terreno
                            ElevatedButton.icon(
                              onPressed: () => _startDrawing(true),
                              icon: Icon(Ionicons.map_outline),
                              label: Text("Novo Terreno"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: (isDrawingLand && isDrawing) ? Colors.green : Colors.grey,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                            
                            // Botão Novo Edifício (apenas se não for baldio)
                            if (widget.isNotWasteland)
                              ElevatedButton.icon(
                                onPressed: landPolygons.isEmpty ? null : () => _startDrawing(false),
                                icon: Icon(Ionicons.business_outline),
                                label: Text("Novo Edifício"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: (isDrawingBuilding && isDrawing) ? Colors.blue : Colors.grey,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                              
                            // Botão Adicionar Ponto Manual
                            ElevatedButton.icon(
                              onPressed: isDrawing ? () => _addPointManually(context) : null,
                              icon: Icon(Ionicons.add_circle_outline),
                              label: Text("Ponto Manual"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDrawing ? DefaultAppTheme.baseColor.withOpacity(0.8) : Colors.grey,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),

                            // Botão Concluir Polígono
                            ElevatedButton.icon(
                              onPressed: isDrawing ? _finishDrawing : null,
                              icon: Icon(Ionicons.checkmark_circle_outline),
                              label: Text("Concluir Polígono"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isDrawing ? Colors.orange : Colors.grey,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                            
                            // Botão Desfazer Ponto
                            ElevatedButton.icon(
                              onPressed: currentDrawingPoints.isNotEmpty ? _undoLastPoint : null,
                              icon: Icon(Ionicons.arrow_undo_outline),
                              label: Text("Desfazer Ponto"),
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                            
                            // Botão Apagar
                            ElevatedButton.icon(
                              onPressed: _clearPolygons,
                              icon: Icon(Ionicons.trash_outline),
                              label: Text(
                                isDrawing 
                                  ? "Cancelar Desenho" 
                                  : (widget.isNotWasteland && buildingPolygons.isNotEmpty) 
                                    ? "Apagar Últ. Edifício" 
                                    : "Apagar Tudo",
                              ),
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Área de Exibição das Áreas
          Positioned(
            bottom: 80,
            left: 20,
            right: 20,
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Área do Terreno:", style: TextStyle(fontWeight: FontWeight.bold)),
                        Text("${areaTerreno.toStringAsFixed(2)} m²"),
                      ],
                    ),
                    if (widget.isNotWasteland) ...[
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Área Construída:", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("${areaConstruida.toStringAsFixed(2)} m²"),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton.icon(
              onPressed: (landPolygons.isNotEmpty && (!widget.isNotWasteland || buildingPolygons.isNotEmpty)) ? _saveAndExit : null,
              icon: Icon(Ionicons.save_outline),
              label: Text("Salvar e Voltar para Confirmação"),
              style: ElevatedButton.styleFrom(
                backgroundColor: DefaultAppTheme.baseColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 15),
                textStyle: TextStyle(fontSize: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}