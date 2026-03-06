import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/AlertDialog/custom.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'dart:math';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ionicons/ionicons.dart';

class AdvancedFullMapPage extends StatefulWidget {
  final Map<String, dynamic> formData;
  final List<List<dynamic>> initialLocationList;
  final List<List<dynamic>> initialBuildingList;

  const AdvancedFullMapPage({
    super.key,
    required this.formData,
    required this.initialLocationList,
    required this.initialBuildingList,
  });

  @override
  State<AdvancedFullMapPage> createState() => _AdvancedFullMapPageState();
}

class _AdvancedFullMapPageState extends State<AdvancedFullMapPage> {
  GoogleMapController? mapController;
  Set<Circle> circles = {};
  Set<Polygon> polygons = {};

  List<LatLng> currentLandPoints = [];
  List<List<LatLng>> landPolygons = [];
  List<List<LatLng>> buildingPolygons = [];

  bool isDrawingLand = true;
  bool isDrawingBuilding = false;
  bool isMapReady = false;
  bool isDrawing = false;
  bool isControlsExpanded = true; 

  double areaTerreno = 0.0;
  double areaConstruida = 0.0;

  bool isLoadingLocation = true;
  LatLng? initialCameraTarget;

  @override
  void initState() {
    super.initState();
    _initializePolygons();
    _loadInitialLocation();
  }

  void _initializePolygons() {
    if (widget.initialLocationList.isNotEmpty) {
      landPolygons = widget.initialLocationList
          .map((list) => list.map((coords) => LatLng(coords[1], coords[0])).toList())
          .toList();
    }
    if (widget.initialBuildingList.isNotEmpty) {
      buildingPolygons = widget.initialBuildingList
          .map((list) => list.map((coords) => LatLng(coords[1], coords[0])).toList())
          .toList();
    }
    _updatePolygons();
    _calculateAreas();
  }

  Future<void> _loadInitialLocation() async {
    try {
      LatLng location = const LatLng(-25.9692, 32.5732);
      var permission = await LocationConf().verifyPermission();
    if (permission == StatusConstants().locationPermissionEnabled) {
      var requestPermission = await LocationConf().requestPermission();
      if (requestPermission == StatusConstants().locationPermissionAccept) {
        Position position = await LocationServices().determinePosition();
        setState(() {
          // locationLat = position.latitude;
          // locationLog = position.longitude;
          location = LatLng(position.latitude, position.longitude);
        });
      } else {
        showAlertInfo();
      }
      // Position position =  await LocationServices().determinePosition();
      // print("Get position $position");
    } else {
      await showErrorAlert();
    }

      setState(() {
        initialCameraTarget = location;
        isLoadingLocation = false;
      });
    } catch (e) {
      showSnackBar(CustomSnackBar().errorSnackBar("Não foi possível obter a localização atual. Usando localização padrão."));
      setState(() {
        initialCameraTarget = const LatLng(-25.9692, 32.5732); // Fallback
        isLoadingLocation = false;
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    setState(() {
      isMapReady = true;
      _startDrawing(true);
    });
  }

  showAlertInfo() {
    CustomAlertDialog().customWarning(
      context,
      StatusConstants().googleLocationServiceNeeded,
      () => _loadInitialLocation(),
    );
  }

  showErrorAlert() async {
    CustomAlertDialog().customError(
      context,
      'Please enable google location service',
      () => SystemServices().closeAplicattion().then((value) => null),
    );
  }

  void _handleMapTap(LatLng point) {
    if (!isDrawing) return;

    setState(() {
      if (isDrawingLand) {
        currentLandPoints.add(point);
        _addCircle(point, Colors.red);
        _updatePolygons();

        if (currentLandPoints.length > 3 && _isSelfIntersecting(currentLandPoints)) {
          showSnackBar(CustomSnackBar().errorSnackBar("As linhas de demarcação do terreno não podem se cruzar."));
          currentLandPoints.removeLast();
          circles.removeWhere((circle) => circle.circleId.value == point.toString());
          _updatePolygons();
        }
      } else if (isDrawingBuilding && landPolygons.isNotEmpty) {
        if (!_isPointInsideLand(point)) {
          showSnackBar(CustomSnackBar().errorSnackBar("O ponto do edifício deve estar dentro da área do terreno demarcado."));
          return;
        }

        currentLandPoints.add(point);
        _addCircle(point, Colors.blue);
        _updatePolygons();

        if (currentLandPoints.length > 3 && _isSelfIntersecting(currentLandPoints)) {
          showSnackBar(CustomSnackBar().errorSnackBar("As linhas de demarcação do edifício não podem se cruzar."));
          currentLandPoints.removeLast();
          circles.removeWhere((circle) => circle.circleId.value == point.toString());
          _updatePolygons();
        }
      }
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

    // p1, q1 e q2 são colineares e q2 está no segmento p1q1
    if (o2 == 0 && _onSegment(p1, q2, q1)) return true;

    // p2, q2 e p1 são colineares e p1 está no segmento p2q2
    if (o3 == 0 && _onSegment(p2, p1, q2)) return true;

    // p2, q2 e q1 são colineares e q1 está no segmento p2q2
    if (o4 == 0 && _onSegment(p2, q1, q2)) return true;

    return false;
  }

  bool _isSelfIntersecting(List<LatLng> points) {
    int n = points.length;
    if (n < 4) return false;

    LatLng pNew = points.last;
    LatLng qNew = points[n - 2];

    // Verifica se o novo segmento (qNew, pNew) cruza algum segmento anterior
    // Exceto os segmentos adjacentes (que compartilham um ponto)
    for (int i = 0; i < n - 3; i++) {
      LatLng pOld = points[i];
      LatLng qOld = points[i + 1];

      if (_doIntersect(pNew, qNew, pOld, qOld)) {
        return true;
      }
    }

    // Verifica o cruzamento com o segmento de fecho (do último ponto ao primeiro)
    if (n > 4) {
      LatLng pOld = points[n - 3];
      LatLng qOld = points[0];
      if (_doIntersect(pNew, qNew, pOld, qOld)) {
        return true;
      }
    }

    return false;
  }

  // Verifica se um ponto está dentro de um polígono (Ray Casting Algorithm)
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

  // Verifica se o ponto está dentro de *qualquer* polígono de terreno
  bool _isPointInsideLand(LatLng point) {
    for (var polygon in landPolygons) {
      if (_isPointInPolygon(point, polygon)) {
        return true;
      }
    }
    return false;
  }

  // Função de cálculo de área (Shoelace Formula - simplificada para Lat/Lon)
  // Nota: Para precisão real, deve-se usar a fórmula de área geodésica.
  // Assumindo que LocationServices().polygonArea(coords) usa a fórmula correta.
  double _calculatePolygonArea(List<LatLng> points) {
    if (points.length < 3) return 0.0;
    // Simulação de chamada à função de serviço
    // Na implementação real, esta função deve chamar o serviço de cálculo de área
    // Ex: return LocationServices().polygonArea(points.map((p) => [p.longitude, p.latitude]).toList());
    
    // Placeholder para cálculo de área (apenas para fins de demonstração)
    double area = 0.0;
    const double earthRadius = 6371000; // Raio da Terra em metros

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
    return area.abs(); // Retorna a área em metros quadrados
  }

  void _calculateAreas() {
    double totalLandArea = 0.0;
    for (var polygon in landPolygons) {
      totalLandArea += _calculatePolygonArea(polygon);
    }

    double totalBuildingArea = 0.0;
    for (var polygon in buildingPolygons) {
      totalBuildingArea += _calculatePolygonArea(polygon);
    }

    setState(() {
      areaTerreno = totalLandArea;
      areaConstruida = totalBuildingArea;
    });
  }

  void _updatePolygons() {
    polygons.clear();
    circles.clear();

    // Adiciona os pontos do polígono em desenho como Circles
    Color pointColor = isDrawingLand ? Colors.red : Colors.blue;
    for (var point in currentLandPoints) {
      _addCircle(point, pointColor);
    }

    // Polígono em desenho
    if (currentLandPoints.length > 1) {
      polygons.add(Polygon(
        polygonId: PolygonId('drawing_polygon'),
        points: currentLandPoints,
        strokeWidth: 2,
        strokeColor: isDrawingLand ? Colors.red : Colors.blue,
        fillColor: (isDrawingLand ? Colors.red : Colors.blue).withOpacity(0.3),
      ));
    }

    // Polígonos de Terreno finalizados
    for (int i = 0; i < landPolygons.length; i++) {
      polygons.add(Polygon(
        polygonId: PolygonId('land_polygon_$i'),
        points: landPolygons[i],
        strokeWidth: 3,
        strokeColor: Colors.green,
        fillColor: Colors.green.withOpacity(0.5),
      ));
      // Adiciona os vértices do polígono finalizado como Circles
      for (var point in landPolygons[i]) {
        _addCircle(point, Colors.green);
      }
    }

    // Polígonos de Edifício finalizados
    for (int i = 0; i < buildingPolygons.length; i++) {
      polygons.add(Polygon(
        polygonId: PolygonId('building_polygon_$i'),
        points: buildingPolygons[i],
        strokeWidth: 2,
        strokeColor: Colors.blue,
        fillColor: Colors.blue.withOpacity(0.5),
      ));
      // Adiciona os vértices do polígono finalizado como Circles
      for (var point in buildingPolygons[i]) {
        _addCircle(point, Colors.blue);
      }
    }
  }

  void _startDrawing(bool isLand) {
    setState(() {
      isDrawingLand = isLand;
      isDrawingBuilding = !isLand;
      isDrawing = true;
      currentLandPoints.clear();
      circles.clear();
      _updatePolygons();
    });
    showSnackBar(CustomSnackBar().infoSnackBar("Comece a marcar os pontos no mapa."));
  }

  void _finishDrawing() {
    if (currentLandPoints.length < 3) {
      showSnackBar(CustomSnackBar().errorSnackBar("Um polígono precisa de pelo menos 3 pontos."));
      setState(() {
        isDrawing = false;
        currentLandPoints.clear();
        circles.clear();
        _updatePolygons();
      });
      return;
    }

    setState(() {
      if (isDrawingLand) {
        landPolygons.add(List.from(currentLandPoints));
        isDrawingLand = false; // Passa para o modo de desenho de edifício
        isDrawingBuilding = true;
        showSnackBar(CustomSnackBar().successSnackBar("Polígono do Terreno finalizado. Agora desenhe os Edifícios."));
      } else if (isDrawingBuilding) {
        buildingPolygons.add(List.from(currentLandPoints));
        showSnackBar(CustomSnackBar().successSnackBar("Polígono do Edifício finalizado."));
      }
      isDrawing = false;
      currentLandPoints.clear();
      circles.clear();
      _calculateAreas();
      _updatePolygons();
    });
  }

  void _undoLastPoint() {
    if (currentLandPoints.isNotEmpty) {
      setState(() {
        currentLandPoints.removeLast();
        _updatePolygons();
      });
    }
  }

  void _clearPolygons() {
    if (isDrawing) {
      setState(() {
        currentLandPoints.clear();
        circles.clear();
        _updatePolygons();
        showSnackBar(CustomSnackBar().infoSnackBar("Desenho atual cancelado."));
      });
      return;
    }

    if (isDrawingLand) {
      if (landPolygons.isNotEmpty) {
        if (buildingPolygons.isEmpty) {
          setState(() {
            landPolygons.clear();
            _calculateAreas();
            _updatePolygons();
            showSnackBar(CustomSnackBar().infoSnackBar("Polígonos de terreno apagados."));
          });
        } else {
          showSnackBar(CustomSnackBar().errorSnackBar("Apague primeiro os polígonos de construção dentro do terreno."));
        }
      } else {
        showSnackBar(CustomSnackBar().errorSnackBar("Não há polígonos de terreno para apagar."));
      }
    } else if (isDrawingBuilding) {
      if (buildingPolygons.isNotEmpty) {
        setState(() {
          buildingPolygons.removeLast();
          _calculateAreas();
          _updatePolygons();
          showSnackBar(CustomSnackBar().infoSnackBar("Último polígono de edifício apagado."));
        });
      } else {
        showSnackBar(CustomSnackBar().errorSnackBar("Não há polígonos de edifício para apagar."));
      }
    }
  }

  void _saveAndExit() {
    if (isDrawing) {
      showSnackBar(CustomSnackBar().errorSnackBar("Finalize o desenho atual antes de avançar."));
      return;
    }
    if (landPolygons.isEmpty) {
      showSnackBar(CustomSnackBar().errorSnackBar("É obrigatório demarcar pelo menos um polígono de terreno."));
      return;
    }

    List<List<dynamic>> finalLandList = landPolygons
        .map((polygon) => polygon.map((point) => [point.longitude, point.latitude]).toList())
        .toList();
    List<List<dynamic>> finalBuildingList = buildingPolygons
        .map((polygon) => polygon.map((point) => [point.longitude, point.latitude]).toList())
        .toList();

    Navigator.pop(context, {
      'formData': widget.formData,
      'land': finalLandList,
      'building': finalBuildingList,
      'area_terreno': areaTerreno.toStringAsFixed(2),
      'area_construida': areaConstruida.toStringAsFixed(2),
    });
  }

  void showSnackBar(SnackBar snackBar) {
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DefaultAppBar.basic(context, "Demarcação de Terreno e Edifícios"),
      body: Stack(
        children: [
          if (isLoadingLocation || initialCameraTarget == null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LoadingIndicator.simpleLoading(),
                  const SizedBox(height: 16),
                  Text("Aguarde enquanto preparamos o mapa...", style: TextStyle(fontSize: 16)),
                ],
              ),
            )
          else
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(
                target: initialCameraTarget!,
                zoom: 14.0,
              ),
              mapType: MapType.hybrid,
              onTap: _handleMapTap,
              circles: circles, // Usar circles
              polygons: polygons,
            ),
     
          if (!isLoadingLocation && initialCameraTarget != null)
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: _buildControlCard(),
            ),

          if (!isLoadingLocation && initialCameraTarget != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: ElevatedButton.icon(
                onPressed: (landPolygons.isNotEmpty && !isDrawing) ? _saveAndExit : null,
                icon: Icon(Ionicons.save_outline),
                label: Text("Confirmar"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DefaultAppTheme.baseColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 15),
                  textStyle: TextStyle(fontSize: 18),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControlCard() {
    return Card(
      elevation: 4,
      child: Column(
        children: [
          ListTile(
            title: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: isDrawing
                  ? Text(
                      isDrawingLand ? "Terreno em Desenho" : "Edifício em Desenho",
                      key: ValueKey<bool>(isDrawingLand),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    )
                  : Text(
                      "Selecione o Modo de Desenho",
                      key: ValueKey<bool>(isDrawing),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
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
          // Conteúdo (Colapsável)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: isControlsExpanded ? null : 0.0,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: isDrawing ? _buildDrawingActions() : _buildModeSelection(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelection() {
    return Row(
      key: const ValueKey<bool>(false),
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        // Novo Terreno
        ElevatedButton.icon(
          onPressed: () => _startDrawing(true),
          icon: Icon(Ionicons.map_outline),
          label: Text("Novo Terreno"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
          ),
        ),
        // Novo Edifício
        ElevatedButton.icon(
          onPressed: landPolygons.isEmpty ? null : () => _startDrawing(false),
          icon: Icon(Ionicons.business_outline),
          label: Text("Novo Edifício"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildDrawingActions() {
    return Row(
      key: const ValueKey<bool>(true),
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        // Concluir
        IconButton(
          onPressed: _finishDrawing,
          icon: Icon(Ionicons.checkmark_circle_outline, color: Colors.orange, size: 30),
          tooltip: "Concluir Polígono",
        ),
        // Desfazer
        IconButton(
          onPressed: currentLandPoints.isNotEmpty ? _undoLastPoint : null,
          icon: Icon(Ionicons.arrow_undo_outline, color: Colors.grey, size: 30),
          tooltip: "Desfazer Último Ponto",
        ),
        // Apagar
        IconButton(
          onPressed: _clearPolygons,
          icon: Icon(Ionicons.trash_outline, color: Colors.red, size: 30),
          tooltip: "Apagar Desenho/Polígono",
        ),
      ],
    );
  }
}
