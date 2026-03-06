import 'package:chokwe_forms/Models/beira/building_characteristics.dart';
import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class FeatureDetailsSheet extends StatefulWidget {
  final GeoFeature feature;
  final List<GeoFeature> buildingsInParcel;
  final VoidCallback onNext;
  final VoidCallback onClose;
  final Function(BuildingCharacteristics p) onLoadCaharcteristic;


  const FeatureDetailsSheet({
    Key? key,
    required this.feature,
    required this.buildingsInParcel,
    required this.onNext,
    required this.onClose,
    required this.onLoadCaharcteristic,
  }) : super(key: key);

  @override
  _FeatureDetailsSheetState createState() => _FeatureDetailsSheetState();
}

class _FeatureDetailsSheetState extends State<FeatureDetailsSheet> {
  Map<String, dynamic>? _buildingDetails;
  bool _isLoading = true;
  String? _errorMessage;
  bool _canShowNextButton = false;
  List<Map<String, dynamic>?> _buildingsDetails = [];

  @override
  void initState() {
    super.initState();
    _loadBuildingDetails();
  }

  @override
  void didUpdateWidget(FeatureDetailsSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feature.id != widget.feature.id || 
        oldWidget.buildingsInParcel.length != widget.buildingsInParcel.length) {
      _loadBuildingDetails();
    }
  }

  Future<void> _loadBuildingDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _buildingDetails = null;
      _buildingsDetails = [];
      _canShowNextButton = false;
    });

    try {
      if (widget.feature.properties.isBuilding) {
        var data = <String, dynamic>{"building_id": widget.feature.id};
        final details = await GenericRequest().validateBuildingCharacteristic(data);
        
        if (details.statusCode != 200) {
          setState(() {
            _errorMessage = details.data["error_message"] ?? "Ocorreu um erro inesperado.";
            _isLoading = false;
            _canShowNextButton = false;
          });
        } else {
          setState(() {
            BuildingCharacteristics p = BuildingCharacteristics.fromJson(details.data["building_details"]);
            widget.onLoadCaharcteristic(p);
            _buildingDetails = details.data["building_details"];
            _isLoading = false;
            _canShowNextButton = _buildingDetails != null && _errorMessage == null;
          });
        }
      } else if (widget.feature.properties.isParcel && widget.buildingsInParcel.isNotEmpty) {
        final List<Map<String, dynamic>?> buildingsDetails = [];
        
        for (final building in widget.buildingsInParcel) {
          try {
            var data = <String, dynamic>{"building_id": building.id};
            final details = await GenericRequest().validateBuildingCharacteristic(data);
            
            if (details.statusCode == 200 && details.data["building_details"] != null) {
              BuildingCharacteristics p = BuildingCharacteristics.fromJson(details.data["building_details"]);
              widget.onLoadCaharcteristic(p);
              buildingsDetails.add(details.data["building_details"]);
            } else {
              buildingsDetails.add(null);
            }
          } catch (e) {
            buildingsDetails.add(null);
          }
        }

        setState(() {
          _buildingsDetails = buildingsDetails;
          _isLoading = false;
          _canShowNextButton = _buildingsDetails.isNotEmpty && 
                              _buildingsDetails.any((detail) => detail != null);
        });
      } else {
        setState(() {
          _isLoading = false;
          _canShowNextButton = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _canShowNextButton = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: _getInitialSheetSize(),
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black12,
              ),
            ],
          ),
          child: Column(
            children: [
              _buildHeader(),
              
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isLoading) _buildLoadingState(),
                      if (_errorMessage != null) _buildErrorState(),
                      if (!_isLoading && _errorMessage == null) 
                        _buildContent(),
                    ],
                  ),
                ),
              ),

              // Botão Avançar (só aparece se tudo estiver ok)
              if (_canShowNextButton)
                Container(
                  padding: EdgeInsets.all(16),
                  color: Colors.white,
                  child: _buildNextButton(),
                ),
            ],
          ),
        );
      },
    );
  }

  double _getInitialSheetSize() {
    if (widget.feature.properties.isParcel && _buildingsDetails.isNotEmpty) {
      return 0.7; // Maior para parcelas com múltiplos edifícios
    }
    return 0.6; // Tamanho padrão
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
          Icon(
            widget.feature.properties.isParcel ? Icons.landscape : Icons.home,
            color: Colors.blue,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.feature.properties.isParcel ? 'Detalhes da Parcela' : 'Detalhes do Edifício',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (widget.feature.properties.isParcel && widget.buildingsInParcel.isNotEmpty)
                  Text(
                    '${widget.buildingsInParcel.length} edifício(s) encontrado(s)',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
          if (_isLoading) ...[
            SizedBox(width: 12),
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
          IconButton(
            icon: Icon(Icons.close, color: Colors.grey),
            onPressed: widget.onClose,
            tooltip: 'Fechar',
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          SizedBox(height: 20),
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            widget.feature.properties.isParcel 
                ? 'Carregando detalhes dos edifícios...' 
                : 'Carregando detalhes...',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: Colors.orange, size: 48),
          SizedBox(height: 16),
          Text(
            'Erro ao carregar detalhes',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
          ),
          SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Erro desconhecido',
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadBuildingDetails,
            icon: Icon(Icons.refresh),
            label: Text('Tentar Novamente'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Informações principais da feature selecionada
        _buildMainFeatureDetails(),
        
        // Se for um building individual, mostra seus detalhes completos
        if (widget.feature.properties.isBuilding && _buildingDetails != null) 
          ..._buildBuildingDetails(_buildingDetails!, widget.feature),
        
        // Se for uma parcela, mostra lista de edifícios com detalhes resumidos
        if (widget.feature.properties.isParcel) 
          _buildParcelBuildingsSection(),
      ],
    );
  }

  Widget _buildMainFeatureDetails() {
    final props = widget.feature.properties;
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.feature.properties.isParcel ? 'Informações da Parcela' : 'Informações do Edifício',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[700]),
          ),
          SizedBox(height: 12),
          if (props.isParcel) ...[
            _buildDetailItem('Número da Parcela', props.parcelNumber ?? 'N/A'),
            _buildDetailItem('Parte do Talhão', props.talhaoPart ?? 'N/A'),
          ],
          if (props.isBuilding) ...[
            _buildDetailItem('Status', _getStatusText(props.status)),
            _buildDetailItem('Tipo de Edifício', _getBuildingTypeText(props.buildingType)),
          ],
          _buildDetailItem('Área', '${props.area.toStringAsFixed(2)} m²'),
        ],
      ),
    );
  }

  Widget _buildParcelBuildingsSection() {
    final validBuildings = _buildingsDetails.where((detail) => detail != null).toList();
    
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.home, color: Colors.blue, size: 20),
              SizedBox(width: 8),
              Text(
                'Edifícios na Parcela',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${validBuildings.length}/${widget.buildingsInParcel.length}',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          
          if (validBuildings.isEmpty)
            _buildNoBuildingsAvailable(),
          
          if (validBuildings.isNotEmpty)
            ...validBuildings.take(2).map((buildingDetail) => 
              _buildBuildingSummaryCard(buildingDetail!)
            ),
          
          if (validBuildings.length > 2)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '... e mais ${validBuildings.length - 2} edifício(s)',
                style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoBuildingsAvailable() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[100]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Os detalhes dos edifícios não estão disponíveis no momento.',
              style: TextStyle(color: Colors.orange[800], fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuildingSummaryCard(Map<String, dynamic> buildingDetail) {
    final pictures = buildingDetail['pictures'] as List<dynamic>? ?? [];
    
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.home, color: Colors.green, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Edifício ${buildingDetail['id']?.toString().substring(0, 8) ?? 'N/A'}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (buildingDetail['construction_year'] != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[100]!),
                    ),
                    child: Text(
                      'Ano: ${buildingDetail['construction_year']}',
                      style: TextStyle(fontSize: 10, color: Colors.green[800]),
                    ),
                  ),
              ],
            ),
            
            SizedBox(height: 8),
            
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                if (buildingDetail['quality_factor_label'] != null)
                  _buildInfoChip('Qualidade: ${buildingDetail['quality_factor_label']}', Colors.blue),
                if (buildingDetail['age_factor'] != null)
                  _buildInfoChip('Idade: ${buildingDetail['age_factor']}', Colors.orange),
                if (pictures.isNotEmpty)
                  _buildInfoChip('${pictures.length} imagem(s)', Colors.purple),
              ],
            ),
            
            if (pictures.isNotEmpty) ...[
              SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: pictures.take(3).length,
                  itemBuilder: (context, index) {
                    final picture = pictures[index];
                    return Container(
                      width: 80,
                      margin: EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: Colors.grey[200],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          picture['image_url_thumbnail'] ?? '',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: Icon(Icons.broken_image, color: Colors.grey[500], size: 20),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500),
      ),
    );
  }

  List<Widget> _buildBuildingDetails(Map<String, dynamic> details, GeoFeature feature) {
    final pictures = details['pictures'] as List<dynamic>? ?? [];
    
    return [
      // Galeria de Imagens
      if (pictures.isNotEmpty) _buildImageGallery(pictures),
      
      // Informações Adicionais
      Container(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detalhes do Edifício',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[700]),
            ),
            SizedBox(height: 12),
            _buildDetailItem('Ano de Construção', details['construction_year']?.toString() ?? 'N/A'),
            _buildDetailItem('Fator de Qualidade', details['quality_factor_label']?.toString() ?? 'N/A'),
            _buildDetailItem('Fator de Idade', details['age_factor']?.toString() ?? 'N/A'),
            _buildDetailItem('Fator de Localização', details['parcel']?['location_factor']?.toString() ?? 'N/A'),
          ],
        ),
      ),

      if (details['parcel'] != null) _buildParcelInfo(details['parcel']),
    ];
  }

  Widget _buildImageGallery(List<dynamic> pictures) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Galeria de Imagens (${pictures.length})',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[700]),
          ),
          SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: pictures.length,
              itemBuilder: (context, index) {
                final picture = pictures[index];
                return Container(
                  width: 160,
                  margin: EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                          child: Image.network(
                            picture['image_url_thumbnail'] ?? '',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                child: Icon(Icons.broken_image, color: Colors.grey[500]),
                              );
                            },
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(8),
                        width: double.infinity,
                        child: Text(
                          picture['title'] ?? 'Imagem ${index + 1}',
                          style: TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParcelInfo(Map<String, dynamic> parcel) {
    return Container(
      padding: EdgeInsets.all(16),
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informações da Parcela Associada',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[700]),
          ),
          SizedBox(height: 8),
          _buildDetailItem('Bairro', parcel['bairro_name'] ?? 'N/A'),
          _buildDetailItem('Zona', parcel['zona_name'] ?? 'N/A'),
          _buildDetailItem('Número da Parcela', parcel['parcel_number'] ?? 'N/A'),
          _buildDetailItem('Área da Parcela', '${parcel['area_parcel']?.toStringAsFixed(2) ?? 'N/A'} m²'),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey[700]),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: TextStyle(color: Colors.grey[900]),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(int? status) {
    switch (status) {
      case 1: return 'Ativo';
      case 2: return 'Inativo';
      default: return 'N/A';
    }
  }

  String _getBuildingTypeText(int? type) {
    switch (type) {
      case 1: return 'Residencial';
      case 2: return 'Comercial';
      case 3: return 'Industrial';
      default: return 'N/A';
    }
  }

  Widget _buildNextButton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton(
        onPressed: widget.onNext,
        style: ElevatedButton.styleFrom(
          backgroundColor: DefaultAppTheme.baseColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: Text(
          'Avançar para Avaliação',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}