import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ionicons/ionicons.dart';

class ConfirmationPage extends StatelessWidget {
  final Map<String, dynamic> formData;
  final Function onConfirm;
  final Function onBack;
  // final GeoFeature? selectedFeature;
  final GeoFeature? selectedFeatureParcel;
  final LatLng? initialLocationCenter;

  const ConfirmationPage({
    super.key,
    required this.formData,
    required this.onConfirm,
    required this.initialLocationCenter,
    required this.onBack,
    // required this.selectedFeature,
    required this.selectedFeatureParcel,
  });

  // Cor principal da aplicação para ênfase
  static final Color _baseColor = DefaultAppTheme.baseColor;
  // Cor secundária mais suave
  static const Color _secondaryColor = Color(0xFF6C757D); // Cinza escuro
  // Cor de fundo dos cards para leveza
  static final Color _cardBackgroundColor = Colors.grey[50]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DefaultAppBar.basic(context, "Confirmação de Dados"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header - Mensagem de Revisão
            _buildHeader(),
            const SizedBox(height: 20),

            // Dados do Formulário
            _buildFormDataSection(),
            const SizedBox(height: 16),

            // Dados Geográficos - Áreas e Coordenadas
            _buildGeographicDataSection(),
            const SizedBox(height: 16),

            // Informações da Parcela
            _buildParcelSection(),
            const SizedBox(height: 16),

            // Informações do Edifício
            _buildBuildingSection(),
            const SizedBox(height: 16),

            // Mapa de Localização
            _buildMapSection(context),
            const SizedBox(height: 24),

            // Botões de Ação
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // --- Widgets Principais (Seções) ---

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: _baseColor.withOpacity(0.08), // Fundo muito suave
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Ionicons.checkmark_circle_outline, 
              color: _baseColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Revise os dados preenchidos",
                  style: DefaultAppTheme().formInputTextSizedStyle(17.0).copyWith(
                    fontWeight: FontWeight.bold,
                    color: _baseColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Confirme se todas as informações estão corretas antes de submeter",
                  style: TextStyle(
                    fontSize: 13,
                    color: _secondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormDataSection() {
    Map<String, dynamic> displayFormData = Map.from(formData);
    
    // Remover campos que serão exibidos em outras seções
    final fieldsToRemove = [
      'landPolygons', 'buildingPolygons', 'area_talhao', 'area_construida',
      'imagem_terreno_path', 'imagem_documento_path', 'latitude', 'longitude',
      'numero_pf', 'unidade_id', 'area_terreno', 'geo_data', 'evaluation_data',
      'has_building_characteristics', 'building_characteristics'
    ];
    
    fieldsToRemove.forEach((field) => displayFormData.remove(field));

    // Filtrar apenas campos com valores válidos
    final validEntries = displayFormData.entries.where((entry) =>
        entry.value.toString().isNotEmpty && 
        entry.value.toString() != 'N/A' &&
        !entry.key.startsWith('tem_')).toList();

    if (validEntries.isEmpty) return const SizedBox.shrink();

    return _buildSectionCard(
      title: "Dados Gerais do Formulário",
      icon: Ionicons.document_text_outline,
      child: Column(
        children: validEntries.map((entry) {
          return _buildInfoRow(
            label: _formatKey(entry.key),
            value: entry.value.toString(),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGeographicDataSection() {
    final String areaTerreno = formData['area_terreno'] ?? 
                              formData['area_talhao'] ?? 
                              _extractAreaFromGeoData('parcels') ?? 
                              'N/A';
    
    final String areaConstruida = formData['area_construida'] ?? 
                                 _extractAreaFromGeoData('geojson_building') ?? 
                                 'N/A';

    return _buildSectionCard(
      title: "Dados Geográficos",
      icon: Ionicons.map_outline,
      child: Column(
        children: [
          _buildAreaInfoRow("Área Total do Terreno", areaTerreno, Colors.green.shade600),
          _buildAreaInfoRow("Área Total Construída", areaConstruida, Colors.blue.shade600),
          if (formData['latitude'] != null && formData['longitude'] != null)
            _buildInfoRow(
              label: "Coordenadas",
              value: "${formData['latitude']}, ${formData['longitude']}",
            ),
        ],
      ),
    );
  }

  Widget _buildParcelSection() {
    final geoData = formData['geo_data'] ?? {};
    final parcels = geoData['parcels'] ?? {};
    
    if (parcels.isEmpty) return const SizedBox.shrink();

    return _buildSectionCard(
      title: "Informações da Parcela (Terreno)",
      icon: Ionicons.location_outline,
      child: _buildParcelDetails(parcels),
    );
  }

  Widget _buildBuildingSection() {
    final hasBuildingCharacteristics = formData['has_building_characteristics'] == true;
    final buildingCharacteristics = formData['building_characteristics'] ?? {};
    final geoData = formData['geo_data'] ?? {};
    final buildings = geoData['geojson_building'] ?? {};

    if (!hasBuildingCharacteristics && buildings.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildSectionCard(
      title: "Informações do Edifício",
      icon: Ionicons.business_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasBuildingCharacteristics) 
            _buildBuildingCharacteristics(buildingCharacteristics),
          
          if (buildings.isNotEmpty)
            _buildBuildingDetails(buildings),
        ],
      ),
    );
  }

  Widget _buildMapSection(BuildContext context) {
    return _buildSectionCard(
      title: "Demarcação Geométrica (Pré-View)",
      icon: Ionicons.map_outline,
      child: _buildMapPreview(context),
    );
  }

  // --- Componentes Reutilizáveis de Design ---

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _baseColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _secondaryColor,
                  ),
                ),
              ],
            ),
            const Divider(height: 20, thickness: 1, color: Color(0xFFE9ECEF)),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              "$label:",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaInfoRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          Text(
            "$value m²",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParcelDetails(Map<String, dynamic> parcels) {
    try {
      final features = parcels['features'] as List? ?? [];
      if (features.isEmpty) return _buildEmptyState("Nenhuma parcela encontrada");

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: features.map((feature) {
          final properties = feature['properties'] ?? {};
          final parcelNumber = selectedFeatureParcel!.properties.parcelNumber?? 'N/A';
          final area = properties['area']?.toStringAsFixed(2) ?? 'N/A';
          final perimeter = properties['perimeter']?.toStringAsFixed(2) ?? 'N/A';

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.green.withOpacity(0.05),
              border: Border.all(color: Colors.green.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  label: "Número da Parcela",
                  value: parcelNumber,
                  valueColor: Colors.green.shade700,
                ),
                _buildInfoRow(
                  label: "Área",
                  value: "${area}m²",
                ),
                if (perimeter != 'N/A')
                  _buildInfoRow(
                    label: "Perímetro",
                    value: "${perimeter}m",
                  ),
              ],
            ),
          );
        }).toList(),
      );
    } catch (e) {
      return _buildErrorState("Erro ao carregar detalhes da parcela");
    }
  }

  Widget _buildBuildingDetails(Map<String, dynamic> buildings) {
    try {
      final features = buildings['features'] as List? ?? [];
      if (features.isEmpty) return _buildEmptyState("Nenhum edifício encontrado");

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: features.map((feature) {
          final properties = feature['properties'] ?? {};
          final area = properties['area']?.toStringAsFixed(2) ?? 'N/A';
          final buildingId = feature['id']?.toString().substring(0, 8) ?? 'N/A';
          final buildingType = properties['building_type'] ?? 'N/A';

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.blue.withOpacity(0.05),
              border: Border.all(color: Colors.blue.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  label: "ID do Edifício",
                  value: buildingId,
                  valueColor: Colors.blue.shade700,
                ),
                _buildInfoRow(
                  label: "Área Construída",
                  value: "${area}m²",
                ),
                if (buildingType != 'N/A')
                  _buildInfoRow(
                    label: "Tipo de Construção",
                    value: buildingType.toString(),
                  ),
              ],
            ),
          );
        }).toList(),
      );
    } catch (e) {
      return _buildErrorState("Erro ao carregar detalhes do edifício");
    }
  }

  Widget _buildBuildingCharacteristics(Map<String, dynamic> characteristics) {
    final List<Widget> characteristicWidgets = [];

    if (characteristics['quality_factor_label'] != null)
      characteristicWidgets.add(_buildInfoRow(
        label: "Qualidade",
        value: characteristics['quality_factor_label'],
      ));
    
    if (characteristics['construction_year'] != null)
      characteristicWidgets.add(_buildInfoRow(
        label: "Ano de Construção",
        value: characteristics['construction_year'].toString(),
      ));
    
    if (characteristics['building_type'] != null)
      characteristicWidgets.add(_buildInfoRow(
        label: "Tipo de Construção",
        value: _mapBuildingType(characteristics['building_type']),
      ));
    
    if (characteristics['age_factor'] != null)
      characteristicWidgets.add(_buildInfoRow(
        label: "Fator de Idade",
        value: characteristics['age_factor'].toString(),
      ));

    if (characteristicWidgets.isEmpty) {
      return _buildEmptyState("Nenhuma característica disponível");
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: _cardBackgroundColor,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: characteristicWidgets,
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: Colors.grey[500],
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Ionicons.warning_outline, color: Colors.orange.shade600, size: 16),
            const SizedBox(width: 8),
            Text(
              message,
              style: TextStyle(
                color: Colors.orange.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapPreview(BuildContext context) {
    Set<Polygon> polygons = {};
    LatLng initialCenter = initialLocationCenter ?? const LatLng(-19.831329564214855, 34.861873615913154);

    try {
      final geoData = formData['geo_data'] ?? {};
      
      final parcels = geoData['parcels'] ?? {};
      final parcelFeatures = parcels['features'] as List? ?? [];
      
      for (int i = 0; i < parcelFeatures.length; i++) {
        final feature = parcelFeatures[i];
        final geometry = feature['geometry'];
        
        if (geometry != null && geometry['type'] == 'Polygon') {
          final coordinates = geometry['coordinates'] as List?;
          if (coordinates != null && coordinates.isNotEmpty) {
            final polygonCoords = coordinates[0] as List? ?? [];
            final points = polygonCoords.map((coord) {
              return LatLng(coord[1] as double, coord[0] as double);
            }).toList();
            
            if (points.isNotEmpty) {
              polygons.add(Polygon(
                polygonId: PolygonId('parcel_$i'),
                points: points,
                strokeWidth: 3,
                strokeColor: Colors.green.shade700, // Cor mais viva
                fillColor: Colors.green.withOpacity(0.2),
              ));
              
              if (i == 0) initialCenter = points[0];
            }
          }
        }
      }

      final buildings = geoData['geojson_building'] ?? {};
      final buildingFeatures = buildings['features'] as List? ?? [];
      print("Building buildingFeatures len ${buildingFeatures.length}");
      
      for (int i = 0; i < buildingFeatures.length; i++) {
  final feature = buildingFeatures[i];
  final geometry = feature['geometry'];
  print("Building type ${geometry['type']}");
  
  if (geometry != null) {
    if (geometry['type'] == 'Polygon') {
      final coordinates = geometry['coordinates'] as List?;
      print("Building coordinates len ${coordinates?.length}");

      if (coordinates != null && coordinates.isNotEmpty) {
        final polygonCoords = coordinates[0] as List? ?? [];
        final points = polygonCoords.map((coord) {
          return LatLng(coord[1] as double, coord[0] as double);
        }).toList();
        
        if (points.isNotEmpty) {
          polygons.add(Polygon(
            polygonId: PolygonId('building_$i'),
            points: points,
            strokeWidth: 2,
            strokeColor: Colors.blue.shade700,
            fillColor: Colors.blue.withOpacity(0.3),
          ));
        }
      }
    } 
    else if (geometry['type'] == 'MultiPolygon') {
      final multiCoordinates = geometry['coordinates'] as List?;
      print("MultiPolygon coordinates len ${multiCoordinates?.length}");

      if (multiCoordinates != null && multiCoordinates.isNotEmpty) {
        // Para MultiPolygon, iteramos sobre cada polígono
        for (int j = 0; j < multiCoordinates.length; j++) {
          final polygonCoordinates = multiCoordinates[j] as List?;
          if (polygonCoordinates != null && polygonCoordinates.isNotEmpty) {
            final polygonCoords = polygonCoordinates[0] as List? ?? [];
            final points = polygonCoords.map((coord) {
              return LatLng(coord[1] as double, coord[0] as double);
            }).toList();
            
            if (points.isNotEmpty) {
              polygons.add(Polygon(
                polygonId: PolygonId('building_${i}_$j'), 
                points: points,
                strokeWidth: 2,
                strokeColor: Color(0xFFF57C00),
                fillColor: Color(0xFFFF9800).withOpacity(0.3),
              ));
            }
          }
        }
      }
    }
  }
}
    } catch (e) {
      print("Erro ao processar polígonos: $e");
    }

    return Container(
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: initialCenter,
            zoom: 19.0,
          ),
          mapType: MapType.hybrid,
          polygons: polygons,
          // Desabilitar interações para um mapa de visualização
          zoomControlsEnabled: false,
          scrollGesturesEnabled: false,
          zoomGesturesEnabled: false,
          tiltGesturesEnabled: false,
          rotateGesturesEnabled: false,
          myLocationButtonEnabled: false,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => onBack(),
            icon: const Icon(Ionicons.arrow_back_outline, size: 20),
            label: const Text("Voltar e Corrigir"),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // Borda mais arredondada
              ),
              side: BorderSide(color: _baseColor.withOpacity(0.7)), // Borda suave
              foregroundColor: _baseColor,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => onConfirm(),
            icon: const Icon(Ionicons.cloud_upload_outline, size: 20),
            label: const Text("Confirmar Envio"),
            style: ElevatedButton.styleFrom(
              backgroundColor: _baseColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10), // Borda mais arredondada
              ),
              elevation: 4, // Leve sombra para destacar a ação principal
            ),
          ),
        ),
      ],
    );
  }

  // --- Funções Auxiliares (Não alteradas, mas necessárias) ---

  String _mapBuildingType(dynamic buildingType) {
    if (buildingType == null) return 'N/A';
    
    switch (buildingType.toString()) {
      case '1': return 'Residencial';
      case '2': return 'Comercial';
      case '3': return 'Industrial';
      default: return buildingType.toString();
    }
  }

  String _formatKey(String key) {
    if (key.isEmpty) return "";
    
    final keyMap = {
      'bairro': 'Bairro',
      'finalidade': 'Finalidade',
      'ano_construcao': 'Ano de Construção',
      'tipo_valor': 'Tipo de Valor',
      'valor_estipulado': 'Valor Estipulado',
      'numero_de_pisos': 'Número de Pisos',
      'numero_de_flats': 'Número de Flats',
      'numero_do_contador': 'Número do Contador',
      'numero_pf': 'Ponto de Fornecimento',
      'unidade_id': 'Unidade Comunal',
      'tipo_construcao': 'Tipo de Construção',
      'classe_imovel': 'Classe do Imóvel',
      'pagamento_ipra': 'Último Pagamento IPRA',
      'situacao': 'Situação',
      'ocupacao': 'Ocupação',
      'patrimonio': 'Patrimônio',
      'finalidade_matola': 'Finalidade (Matola)',
      'conflitos': 'Conflitos',
      'observacoes_matola': 'Observações',
    };
    
    if (keyMap.containsKey(key)) {
      return keyMap[key]!;
    }
    
    return key.replaceAll('_', ' ').split(' ').map((word) => 
      word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : ''
    ).join(' ');
  }

  String? _extractAreaFromGeoData(String featureType) {
    try {
      final geoData = formData['geo_data'] ?? {};
      final featuresData = geoData[featureType] ?? {};
      final features = featuresData['features'] as List? ?? [];
      
      if (features.isNotEmpty) {
        final firstFeature = features[0];
        final properties = firstFeature['properties'] ?? {};
        final area = properties['area'];
        
        if (area != null) {
          return area.toStringAsFixed(2);
        }
      }
    } catch (e) {
      print("Erro ao extrair área: $e");
    }
    
    return null;
  }
}