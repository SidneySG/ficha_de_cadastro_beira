import 'package:chokwe_forms/Models/beira/terreno.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/beira/terreno_details_sheet.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/beira/terreno_service.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;
  final TerrenoService _terrenoService = TerrenoService();
  Set<Polygon> _polygons = {};
  bool _isLoading = true;
  String _errorMessage = '';
  LatLng _currentLocation = const LatLng(-23.5505, -46.6333);

  @override
  void initState() {
    super.initState();
    _determinePositionAndLoadData();
  }


  Future<void> _determinePositionAndLoadData() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _errorMessage = 'Serviços de localização estão desabilitados.';
        _isLoading = false;
      });
      _loadTerrenos(_currentLocation.latitude, _currentLocation.longitude);
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _errorMessage = 'Permissão de localização negada.';
          _isLoading = false;
        });
        _loadTerrenos(_currentLocation.latitude, _currentLocation.longitude);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _errorMessage = 'Permissão de localização negada permanentemente.';
        _isLoading = false;
      });
      _loadTerrenos(_currentLocation.latitude, _currentLocation.longitude);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      _currentLocation = LatLng(position.latitude, position.longitude);
      mapController?.animateCamera(CameraUpdate.newLatLng(_currentLocation));
      await _loadTerrenos(position.latitude, position.longitude);
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao obter localização: ${e.toString()}';
        _isLoading = false;
      });
      _loadTerrenos(_currentLocation.latitude, _currentLocation.longitude);
    }
  }


  Future<void> _loadTerrenos(double lat, double lng) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final terrenos = await _terrenoService.buscarTerrenosPorLocalizacao(lat, lng);
      _polygons = _createPolygons(terrenos);
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao carregar terrenos: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Set<Polygon> _createPolygons(List<Terreno> terrenos) {
    final Set<Polygon> polygons = {};
    for (var terreno in terrenos) {
      polygons.add(
        Polygon(
          polygonId: PolygonId(terreno.id),
          points: terreno.coordenadas,
          strokeWidth: 2,
          strokeColor: terreno.cor.withOpacity(0.8),
          fillColor: terreno.cor.withOpacity(0.3),
          consumeTapEvents: true,
          onTap: () => _showTerrenoDetails(terreno),
        ),
      );
    }
    return polygons;
  }

  void _showTerrenoDetails(Terreno terreno) {
    // showModalBottomSheet(
    //   context: context,
    //   isScrollControlled: true,
    //   backgroundColor: Colors.transparent,
    //   builder: (context) => TerrenoDetailsSheet(terreno: terreno),
    // );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terrenos GeoJSON'),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.hybrid,
            initialCameraPosition: CameraPosition(
              target: _currentLocation,
              zoom: 15,
            ),
            onMapCreated: (GoogleMapController controller) {
              mapController = controller;
            },
            polygons: _polygons,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            ),
          if (_errorMessage.isNotEmpty)
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
