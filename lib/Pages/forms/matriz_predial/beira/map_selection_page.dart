import 'dart:async';
import 'dart:convert';
import 'package:chokwe_forms/Pages/forms/matriz_predial/advanced_form.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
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

class MapSelectionPage extends StatefulWidget {
  const MapSelectionPage({super.key});

  @override
  State<MapSelectionPage> createState() => _MapSelectionPageState();
}

class _MapSelectionPageState extends State<MapSelectionPage> {
  GoogleMapController? mapController;
  Set<Polygon> polygons = {};
  bool isLoading = true;
  LatLng _initialCenter = const LatLng(-25.9692, 32.5732);
  
  double locationLat = 0;
  double locationLog = 0;

  CameraPosition _kInitialPosition = CameraPosition(
    target: LatLng(-25.9692, 32.5732),
    zoom: 14.0,
  );

  Map<String, Map<String, dynamic>> _propertyData = {};
  String? _selectedPropertyId;
  final Completer<GoogleMapController> _controllerCompleter = Completer();

  bool _isMapTouched = false;

  @override
  void initState() {
    super.initState();
    _fetchAndLoadPolygons(); 
  }

  trackLocation() async {
    var permission = await LocationConf().verifyPermission();
    if (permission == StatusConstants().locationPermissionEnabled) {
      var requestPermission = await LocationConf().requestPermission();
      if (requestPermission == StatusConstants().locationPermissionAccept) {
        Position position = await LocationServices().determinePosition();
        setState(() {
          locationLat = position.latitude;
          locationLog = position.longitude;
          _kInitialPosition = CameraPosition(
            target: LatLng(-25.966995218509, 32.585897885263),
            zoom: 14.0,
          );
        });
      } else {
        showAlertInfo();
      }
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

  Future<void> _fetchAndLoadPolygons() async {
    setState(() { isLoading = true; });

    try {
      await trackLocation();

      var data = <String, dynamic>{};
      data['latitude'] = "-25.966995218509";
      data['longitude'] = "32.585897885263";
      data['distance'] = "2";

      final apiResponse = await GenericRequest().fetchGeoJsonProperties(data); 
      
      final List<dynamic> featuresList = apiResponse.data['data'] as List<dynamic>;

      Map<String, Map<String, dynamic>> properties = {};
      Set<Polygon> newPolygons = {};

      for (var rawFeature in featuresList) {
        final geoJsonFeature = json.decode(rawFeature['geojson']);
        final propertiesData = geoJsonFeature['properties'];
        final geometry = geoJsonFeature['geom'];
        final id = propertiesData['parcel_id'].toString();
       
        final areaBuilding = propertiesData['area_building'] is num 
            ? propertiesData['area_building'] as num 
            : double.tryParse(propertiesData['area_building'].toString()) ?? 0.0;
        final isOccupied = areaBuilding > 0;
        
        List<LatLng> polygonPoints = _geoJsonToLatLng(geometry['coordinates'][0]);
        
        if (polygonPoints.isNotEmpty) {
            newPolygons.add(Polygon(
                polygonId: PolygonId(id),
                points: polygonPoints,
                strokeWidth: 3, 
                strokeColor: _getPropertyColor(isOccupied),
                fillColor: _getPropertyColor(isOccupied).withOpacity(0.5),
                consumeTapEvents: true,
                onTap: () {
                  print("Polygon tapped: $id");
                  _onPolygonTapped(id);
                },
            ));
            
            properties[id] = {
                'id': id,
                'points': polygonPoints, 
                'owner_name': propertiesData['bairro_name'] ?? 'Proprietário Desconhecido', 
                'area_terreno': (propertiesData['area_parcel'] as num).toStringAsFixed(2), 
                'area_construida': areaBuilding.toStringAsFixed(2),
                'is_occupied': isOccupied,
                'map_image_url': 'https://via.placeholder.com/400x200?text=Terreno+${propertiesData['bairro_name']}',
            };
        }
      }

      setState(() {
        _propertyData = properties;
        polygons = newPolygons;
        isLoading = false;
      });

    } catch (e) {
      showSnackBar(CustomSnackBar().errorSnackBar("Falha ao carregar dados do mapa: $e"));
      setState(() {
        isLoading = false;
      });
    }
  }

  List<LatLng> _geoJsonToLatLng(List<dynamic> coords) {
    return coords.map((c) => LatLng(c[1] as double, c[0] as double)).toList();
  }
  
  Color _getPropertyColor(bool isOccupied) {
    return isOccupied ? Colors.green : Colors.red;
  }

  void _onMapCreated(GoogleMapController controller) {
    if (!_controllerCompleter.isCompleted) {
      _controllerCompleter.complete(controller);
    }
    mapController = controller;
  }
  
  void _onPolygonTapped(String id) {
    print("Polygon tapped successfully: $id");
    setState(() {
      _selectedPropertyId = id;
    });
    _showPropertyDetails(id);
  }

  // SOLUÇÃO ALTERNATIVA: Detectar toque no mapa e verificar se foi em um polígono
  void _onMapTap(LatLng position) {
    print("Map tapped at: $position");
    
    // Verificar se o toque foi dentro de algum polígono
    for (var polygon in polygons) {
      if (_isPointInPolygon(position, polygon.points)) {
        print("Tapped inside polygon: ${polygon.polygonId.value}");
        _onPolygonTapped(polygon.polygonId.value);
        return;
      }
    }
  }
  
  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int i, j = polygon.length - 1;
    bool isInside = false;
    
    for (i = 0; i < polygon.length; i++) {
      if ((polygon[i].longitude > point.longitude) != (polygon[j].longitude > point.longitude) &&
          (point.latitude < (polygon[j].latitude - polygon[i].latitude) * 
          (point.longitude - polygon[i].longitude) / 
          (polygon[j].longitude - polygon[i].longitude) + polygon[i].latitude)) {
        isInside = !isInside;
      }
      j = i;
    }
    
    return isInside;
  }
  
  void _showPropertyDetails(String id) {
    final data = _propertyData[id];
    if (data == null) {
      print("No data found for id: $id");
      showSnackBar(CustomSnackBar().errorSnackBar("Dados não encontrados para o terreno selecionado"));
      return;
    }
    
    final imageUrl = data['map_image_url'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Detalhes do Terreno", 
                    style: DefaultAppTheme().formInputTextSizedStyle(18.0).copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 150,
                    color: Colors.grey[200],
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Ionicons.image_outline, size: 40, color: Colors.grey),
                          SizedBox(height: 8),
                          Text("Imagem Indisponível", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Detalhes
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildDetailRow("Bairro:", data['owner_name'] ?? 'N/A'),
                      _buildDetailRow("Área Total:", "${data['area_terreno']} m²"),
                      _buildDetailRow("Área Construída:", "${data['area_construida']} m²"),
                      _buildDetailRow(
                        "Status:", 
                        data['is_occupied'] ? "Ocupado (Construído)" : "Vago", 
                        color: data['is_occupied'] ? Colors.green : Colors.red
                      ),
                      SizedBox(height: 20),
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue, size: 20),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Dados da parcela seliconada!",
                                style: TextStyle(color: Colors.blue[800], fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context); 
                    _selectPropertyAndNavigate(data);
                  },
                  // icon: Icon(Ionicons.cloud_upload_outline, color: Colors.white, size: 20),
                  label: Text(
                    "Formulário", 
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DefaultAppTheme.baseColor,
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label, 
            style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey[700]),
          ),
          Text(
            value, 
            style: TextStyle(
              color: color ?? Colors.black87, 
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
  
  void _selectPropertyAndNavigate(Map<String, dynamic> propertyData) {
    List<List<dynamic>> apiPolygons = (propertyData['points'] as List<LatLng>)
        .map((point) => [point.longitude, point.latitude]).toList();

    final selectedFormData = {
        'terreno_id': propertyData['id'],
        'proprietario_nome': propertyData['owner_name'],
        'area_terreno': propertyData['area_terreno'],
        'area_construida': propertyData['area_construida'],
        'polygons_data': [apiPolygons], 
    };
    
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => AdvancedFormMatrizPredial(
                solicitationId: propertyData['id'],
                initialMapData: selectedFormData,
            ),
        ),
    );
  }

  showSnackBar(SnackBar snackBar) {
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DefaultAppBar.basic(context, "Matriz Predial"),
      body: isLoading
          ? Center(child: LoadingIndicator.simpleLoading())
          : Stack(
              children: [
                GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: _kInitialPosition,
                  mapType: MapType.hybrid,
                  polygons: polygons,
                  myLocationButtonEnabled: true,
                  myLocationEnabled: true,
                  onTap: _onMapTap,
                  compassEnabled: true,
                  zoomControlsEnabled: true,
                ),
                

                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app, color: DefaultAppTheme.baseColor, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Toque em qualquer polígono colorido para selecionar um terreno",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}