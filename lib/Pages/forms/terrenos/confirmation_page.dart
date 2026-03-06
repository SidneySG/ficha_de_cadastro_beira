// Ficheiro: confirmation_page.dart

import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ionicons/ionicons.dart';

class ConfirmationPage extends StatelessWidget {
  final Map<String, dynamic> formData;
  final Function onConfirm;
  final Function onBack; // Função para voltar ao mapa

  const ConfirmationPage({
    super.key,
    required this.formData,
    required this.onConfirm,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DefaultAppBar.basic(context, "Confirmação de Dados", 
        // onPressed: () {
        //   // Garante que o back do AppBar também chame onBack (para editar o mapa)
        //   onBack();
        // }
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Revise os dados preenchidos:",
              style: DefaultAppTheme().formInputTextSizedStyle(20.0),
            ),
            const SizedBox(height: 16),

            _buildFormDataSummary(),
            const SizedBox(height: 24),

            Text(
              "Dados Geográficos Calculados:",
              style: DefaultAppTheme().formInputTextSizedStyle(20.0),
            ),
            const SizedBox(height: 16),
            _buildAreaSummary(),
            const SizedBox(height: 24),

            Text(
              "Demarcação Geométrica:",
              style: DefaultAppTheme().formInputTextSizedStyle(20.0),
            ),
            const SizedBox(height: 16),
            _buildMapPreview(context),
            const SizedBox(height: 32),

            // Botões de Ação
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => onBack(), // Volta ao formulário/mapa
                    icon: const Icon(Ionicons.arrow_back_outline),
                    label: const Text("Voltar e Corrigir"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      textStyle: const TextStyle(fontSize: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),

                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => onConfirm(), // Confirma e submete
                    icon: const Icon(Ionicons.cloud_upload_outline),
                    label: const Text("Confirmar"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DefaultAppTheme.baseColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      textStyle: const TextStyle(fontSize: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormDataSummary() {
    Map<String, dynamic> displayFormData = Map.from(formData);
    // Limpar chaves que são dados técnicos ou geográficos
    displayFormData.removeWhere((key, value) => [
      'landPolygons', 'buildingPolygons', 'area_terreno', 'area_construida', 
      'map_image_path', 'initial_lat', 'initial_log', 
      'solicitation_id', 
    ].contains(key));
    
    // Mapear chaves para nomes amigáveis
    final Map<String, String> keyLabels = {
      'access_controller_text': 'Acesso',
      'is_not_wasteland': 'Terreno Baldio',
      'str_date_controler_text': 'Ano de Construção',
      'string_type_stipulated_value': 'Tipo de Valor',
      'activity_value_type_controler': 'Valor da Actividade',
      'confort_nort': 'Conforto Norte',
      'confort_sul': 'Conforto Sul',
      'confort_este': 'Conforto Este',
      'confort_oest': 'Conforto Oeste',
      // Adicionar mais chaves conforme necessário
    };


    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: displayFormData.entries.map((entry) {
            String label = keyLabels[entry.key] ?? _formatKey(entry.key);
            String value = entry.value.toString();
            
            // Tratamento especial para booleanos
            if (entry.key == 'is_not_wasteland') {
               value = entry.value ? 'Não (Tem Construção)' : 'Sim (É Baldio)';
            }
            if (entry.key == 'is_calculated_type_stipulated_value') {
               // Ignorar se o tipo for 'Calculado' para evitar redundância
               if (!formData['is_calculated_type_stipulated_value'] && entry.key == 'is_calculated_type_stipulated_value') {
                   return const SizedBox.shrink();
               }
            }


            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$label:",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(value)),
                ],
              ),
            );
          }).toList().where((w) => w is! SizedBox).toList(),
        ),
      ),
    );
  }

  Widget _buildAreaSummary() {
    // Note: area_terreno e area_construida são doubles no _mappingData, convertidos aqui
    final String areaTerreno = (formData['area_terreno'] as double?)?.toStringAsFixed(2) ?? 'N/A';
    final String areaConstruida = (formData['area_construida'] as double?)?.toStringAsFixed(2) ?? 'N/A';
    final List<List<dynamic>> landPolygons = formData['landPolygons']?[0] ?? []; // Assume-se uma lista de coordenadas
    final List<List<dynamic>> buildingPolygons = formData['buildingPolygons']?[0] ?? [];

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAreaRow("ÁREA TOTAL DO TERRENO", areaTerreno, Colors.green),
            _buildAreaRow("ÁREA TOTAL CONSTRUÍDA", areaConstruida, Colors.blue),
            const Divider(),
            Text("Polígono de Terreno: ${landPolygons.isNotEmpty ? '1' : '0'} polígono(s)"),
            Text("Polígono de Edifícios: ${buildingPolygons.isNotEmpty ? '1' : '0'} polígono(s)"),
          ],
        ),
      ),
    );
  }

  Widget _buildAreaRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            "$value m²",
            style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 16),
          ),
        ],
      ),
    );
  }

  String _formatKey(String key) {
    if( key.isEmpty) return "";
    return key.replaceAll('_', ' ').split(' ').map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '').join(' ');
  }

  Widget _buildMapPreview(BuildContext context) {
    final List<List<dynamic>> landPolygons = formData['landPolygons']?[0] ?? [];
    final List<List<dynamic>> buildingPolygons = formData['buildingPolygons']?[0] ?? [];

    Set<Polygon> polygons = {};

    // Adiciona Terreno
    if (landPolygons.isNotEmpty) {
      List<LatLng> points = landPolygons.map((coords) => LatLng(coords[1], coords[0])).toList();
      polygons.add(Polygon(
        polygonId: const PolygonId('land_preview_0'),
        points: points,
        strokeWidth: 3,
        strokeColor: Colors.green,
        fillColor: Colors.green.withOpacity(0.5),
      ));
    }

    // Adiciona Edifício
    if (buildingPolygons.isNotEmpty) {
      List<LatLng> points = buildingPolygons.map((coords) => LatLng(coords[1], coords[0])).toList();
      polygons.add(Polygon(
        polygonId: const PolygonId('building_preview_0'),
        points: points,
        strokeWidth: 2,
        strokeColor: Colors.blue,
        fillColor: Colors.blue.withOpacity(0.5),
      ));
    }

    LatLng initialCenter = landPolygons.isNotEmpty
        ? LatLng(landPolygons[0][1], landPolygons[0][0]) 
        : const LatLng(-25.9692, 32.5732);

    return Container(
      height: MediaQuery.of(context).size.height * 0.4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DefaultAppTheme.baseColor),
      ),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: initialCenter,
          zoom: 14.0,
        ),
        mapType: MapType.hybrid,
        polygons: polygons,
        zoomControlsEnabled: false,
        scrollGesturesEnabled: false,
        zoomGesturesEnabled: false,
        tiltGesturesEnabled: false,
        rotateGesturesEnabled: false,
      ),
    );
  }
}