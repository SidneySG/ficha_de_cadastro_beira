import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'dart:math';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ionicons/ionicons.dart';

class MapPage extends StatefulWidget {
  final List<List<dynamic>> initialLocationList;
  final List<List<dynamic>> initialBuildingList;

  const MapPage({
    super.key,
    required this.initialLocationList,
    required this.initialBuildingList,
  });

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? mapController;
  Set<Marker> markers = {};
  Set<Polygon> polygons = {};

  List<LatLng> currentLandPoints = [];
  List<List<LatLng>> landPolygons = [];
  List<List<LatLng>> buildingPolygons = [];

  bool isDrawingLand = true; // Estado para alternar entre desenhar Terreno e Edifício
  bool isDrawingBuilding = false;
  bool isMapReady = false;
  bool isDrawing = false; // Indica se o usuário está ativamente desenhando um polígono

  // Ponto inicial do mapa (pode ser adaptado para a localização do agente)
  static const CameraPosition _kInitialPosition = CameraPosition(
    target: LatLng(-25.9692, 32.5732), // Maputo, Moçambique (Pode ser ajustado)
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    _initializePolygons();
  }

  void _initializePolygons() {
    // Converter as coordenadas iniciais (se houver) para LatLng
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
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    setState(() {
      isMapReady = true;
    });
  }

  void _handleMapTap(LatLng point) {
    if (!isDrawing) return;

    setState(() {
      if (isDrawingLand) {
        currentLandPoints.add(point);
        markers.add(Marker(
          markerId: MarkerId(point.toString()),
          position: point,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed),
        ));
        _updatePolygons();

        // Validação de não cruzamento (Terreno)
        if (currentLandPoints.length > 3 && _isSelfIntersecting(currentLandPoints)) {
          showSnackBar(CustomSnackBar().errorSnackBar("As linhas de demarcação do terreno não podem se cruzar."));
          currentLandPoints.removeLast(); // Remove o último ponto que causou o cruzamento
          markers.removeWhere((marker) => marker.markerId.value == point.toString());
          _updatePolygons();
        }
      } else if (isDrawingBuilding && landPolygons.isNotEmpty) {
        // Lógica para desenhar edifício
        if (!_isPointInsideLand(point)) {
          showSnackBar(CustomSnackBar().errorSnackBar("O ponto do edifício deve estar dentro da área do terreno demarcado."));
          return;
        }

        currentLandPoints.add(point);
        markers.add(Marker(
          markerId: MarkerId(point.toString()),
          position: point,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue),
        ));
        _updatePolygons();

        // Validação de não cruzamento (Edifício)
        if (currentLandPoints.length > 3 && _isSelfIntersecting(currentLandPoints)) {
          showSnackBar(CustomSnackBar().errorSnackBar("As linhas de demarcação do edifício não podem se cruzar."));
          currentLandPoints.removeLast(); // Remove o último ponto que causou o cruzamento
          markers.removeWhere((marker) => marker.markerId.value == point.toString());
          _updatePolygons();
        }
      }
    });
  }

  // --- Lógica de Geometria ---

  // Função auxiliar para verificar se dois segmentos de linha (p1, q1) e (p2, q2) se intersectam.
  // Baseado no algoritmo de orientação.
  int _orientation(LatLng p, LatLng q, LatLng r) {
    double val = (q.longitude - p.longitude) * (r.latitude - q.latitude) -
        (q.latitude - p.latitude) * (r.longitude - q.longitude);

    if (val == 0) return 0; // Colinear
    return (val > 0) ? 1 : 2; // 1: Horário (Clockwise), 2: Anti-horário (Counterclockwise)
  }

  // Função auxiliar para verificar se o ponto q está no segmento de linha (p, r).
  bool _onSegment(LatLng p, LatLng q, LatLng r) {
    return (q.latitude <= max(p.latitude, r.latitude) &&
        q.latitude >= min(p.latitude, r.latitude) &&
        q.longitude <= max(p.longitude, r.longitude) &&
        q.longitude >= min(p.longitude, r.longitude));
  }

  // Verifica se os segmentos de linha (p1, q1) e (p2, q2) se intersectam.
  bool _doIntersect(LatLng p1, LatLng q1, LatLng p2, LatLng q2) {
    int o1 = _orientation(p1, q1, p2);
    int o2 = _orientation(p1, q1, q2);
    int o3 = _orientation(p2, q2, p1);
    int o4 = _orientation(p2, q2, q1);

    // Caso Geral
    if (o1 != 0 && o2 != 0 && o3 != 0 && o4 != 0 && o1 != o2 && o3 != o4) {
      return true;
    }

    // Casos Especiais (Colinear) - Não deve ser permitido o cruzamento, mas a sobreposição de vértices é aceitável.
    // Para o contexto de polígonos, queremos evitar cruzamentos internos.

    // p1, q1 e p2 são colineares e p2 está no segmento p1q1
    if (o1 == 0 && _onSegment(p1, p2, q1)) return true;

    // p1, q1 e q2 são colineares e q2 está no segmento p1q1
    if (o2 == 0 && _onSegment(p1, q2, q1)) return true;

    // p2, q2 e p1 são colineares e p1 está no segmento p2q2
    if (o3 == 0 && _onSegment(p2, p1, q2)) return true;

    // p2, q2 e q1 são colineares e q1 está no segmento p2q2
    if (o4 == 0 && _onSegment(p2, q1, q2)) return true;

    return false;
  }

  // Função de validação de não cruzamento para o polígono em desenho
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

  void _updatePolygons() {
    polygons.clear();

    // Polígono em desenho
    if (currentLandPoints.length > 2) {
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
    }
  }

  void _startDrawing(bool isLand) {
    setState(() {
      isDrawingLand = isLand;
      isDrawingBuilding = !isLand;
      isDrawing = true;
      currentLandPoints.clear();
      markers.clear();
    });
    showSnackBar(CustomSnackBar().infoSnackBar("Comece a marcar os pontos no mapa."));
  }

  void _finishDrawing() {
    if (currentLandPoints.length < 3) {
      showSnackBar(CustomSnackBar().errorSnackBar("Um polígono precisa de pelo menos 3 pontos."));
      setState(() {
        isDrawing = false;
        currentLandPoints.clear();
        markers.clear();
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
      markers.clear();
      _updatePolygons();
    });
  }

  void _undoLastPoint() {
    if (currentLandPoints.isNotEmpty) {
      setState(() {
        currentLandPoints.removeLast();
        markers.remove(markers.last);
        _updatePolygons();
      });
    }
  }

  void _clearPolygons() {
    if (isDrawing) {
      // Se estiver a desenhar, apenas limpa os pontos atuais
      setState(() {
        currentLandPoints.clear();
        markers.clear();
        _updatePolygons();
        showSnackBar(CustomSnackBar().infoSnackBar("Desenho atual cancelado."));
      });
      return;
    }

    // Lógica de exclusão de polígonos finalizados
    if (isDrawingLand) {
      if (landPolygons.isNotEmpty) {
        if (buildingPolygons.isEmpty) {
          setState(() {
            landPolygons.clear();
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
          _updatePolygons();
          showSnackBar(CustomSnackBar().infoSnackBar("Último polígono de edifício apagado."));
        });
      } else {
        showSnackBar(CustomSnackBar().errorSnackBar("Não há polígonos de edifício para apagar."));
      }
    }
  }

  void _saveAndExit() {
    // Converter LatLng de volta para o formato [lon, lat]
    List<List<dynamic>> finalLandList = landPolygons
        .map((polygon) => polygon.map((point) => [point.longitude, point.latitude]).toList())
        .toList();
    List<List<dynamic>> finalBuildingList = buildingPolygons
        .map((polygon) => polygon.map((point) => [point.longitude, point.latitude]).toList())
        .toList();

    Navigator.pop(context, {
      'land': finalLandList,
      'building': finalBuildingList,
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
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: _kInitialPosition,
            mapType: MapType.hybrid, // Mapa Satélite para melhor visualização
            onTap: _handleMapTap,
            markers: markers,
            polygons: polygons,
          ),
          
          // Barra de Controles
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isDrawingLand ? "Modo: Desenhar Terreno" : "Modo: Desenhar Edifício",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 4.0,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _startDrawing(true),
                          icon: Icon(Ionicons.map_outline),
                          label: Text("Novo Terreno"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDrawingLand ? Colors.green : Colors.grey,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: landPolygons.isEmpty ? null : () => _startDrawing(false),
                          icon: Icon(Ionicons.business_outline),
                          label: Text("Novo Edifício"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDrawingBuilding ? Colors.blue : Colors.grey,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: isDrawing ? _finishDrawing : null,
                          icon: Icon(Ionicons.checkmark_circle_outline),
                          label: Text("Concluir Polígono"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDrawing ? Colors.orange : Colors.grey,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: currentLandPoints.isNotEmpty ? _undoLastPoint : null,
                          icon: Icon(Ionicons.arrow_undo_outline),
                          label: Text("Desfazer Ponto"),
                        ),
                        ElevatedButton.icon(
                          onPressed: _clearPolygons,
                          icon: Icon(Ionicons.trash_outline),
                          label: Text("Apagar"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Botão de Salvar e Sair
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton.icon(
              onPressed: (landPolygons.isNotEmpty || buildingPolygons.isNotEmpty) ? _saveAndExit : null,
              icon: Icon(Ionicons.save_outline),
              label: Text("Salvar e Voltar ao Formulário"),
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
}
