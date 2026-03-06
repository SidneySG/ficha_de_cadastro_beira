import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:chokwe_forms/Models/beira/property_evaluation_models.dart';
import 'package:chokwe_forms/Pages/forms/beira/matriz_predial/base_form.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/dropDown/CustomSelectScrollbar.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class PropertyEvaluationPage extends StatefulWidget {
  final LatLng? initialCenter;
  final Map<String, dynamic> geoData;
  final GeoFeature? selectedFeature;
  final GeoFeature? selectedFeatureParcel;

  const PropertyEvaluationPage({
    Key? key,
    required this.geoData,
    this.selectedFeature,
    this.initialCenter,
    this.selectedFeatureParcel,
  }) : super(key: key);

  @override
  _PropertyEvaluationPageState createState() => _PropertyEvaluationPageState();
}

class _PropertyEvaluationPageState extends State<PropertyEvaluationPage> {
  final PropertyEvaluationForm _form = PropertyEvaluationForm();
  
  PropertyEvaluationData? _evaluationData;
  bool _isLoading = true;
  bool _isSaving = false;

  // Controles para os dropdowns
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown3 = false;
  bool isStrechedDropDown4 = false;
  bool isStrechedDropDown5 = false;
  bool isStrechedDropDown6 = false;
  bool isStrechedDropDown7 = false;
  bool isStrechedDropDown8 = false;
  bool isStrechedDropDown9 = false;
  bool isStrechedDropDown10 = false;
  bool isStrechedDropDown11 = false;
  bool isStrechedDropDown12 = false;
  bool isStrechedDropDown13 = false;
  bool isStrechedDropDown14 = false;

  String buildingTypeValue = '';
  String buildingTypeCode = '';
  String floorsAmountValue = '';
  String floorsAmountCode = '';
  String wallsMaterialValue = '';
  String wallsMaterialCode = '';
  String roofMaterialValue = '';
  String roofMaterialCode = '';
  String windowFramesMaterialValue = '';
  String windowFramesMaterialCode = '';
  String doorMaterialValue = '';
  String doorMaterialCode = '';
  String poolPresenceValue = '';
  String poolPresenceCode = '';
  String coatingMaterialValue = '';
  String coatingMaterialCode = '';
  String fenceTypeValue = '';
  String fenceTypeCode = '';
  String fenceMaterialValue = '';
  String fenceMaterialCode = '';
  String verandaTypeValue = '';
  String verandaTypeCode = '';
  String garagePresenceValue = '';
  String garagePresenceCode = '';
  String roadAccessibilityValue = '';
  String roadAccessibilityCode = '';
  String qualityFactorValue = '';
  String qualityFactorCode = '';

  @override
  void initState() {
    super.initState();
    _loadEvaluationData();
  }

  Future<void> _loadEvaluationData() async {
    setState(() => _isLoading = true);
    try {
      _evaluationData = await GenericRequest().getEvaluationData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar dados de avaliação: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _collapseAllDropdowns() {
    setState(() {
    isStrechedDropDown1 = false;
    isStrechedDropDown2 = false;
    isStrechedDropDown3 = false;
    isStrechedDropDown4 = false;
    isStrechedDropDown5 = false;
    isStrechedDropDown6 = false;
    isStrechedDropDown7 = false;
    isStrechedDropDown8 = false;
    isStrechedDropDown9 = false;
    isStrechedDropDown10 = false;
    isStrechedDropDown11 = false;
    isStrechedDropDown12 = false;
    isStrechedDropDown13 = false;
    isStrechedDropDown14 = false;
  });
  }

  Widget _buildDropdownField({
    required String label,
    required String currentValue,
    required bool isExpanded,
    required bool isLoading,
    required VoidCallback onTap,
    required Widget listBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel(isLoading ? 'Carregando $label...' : label),
        SizedBox(height: MediaQuery.of(context).size.height * 0.003),
        CustomSelectScrollbar(
          selectedText: currentValue,
          isExpanded: isExpanded,
          onTap: onTap,
          maxHeight: MediaQuery.of(context).size.height * 0.2,
          child: listBuilder,
        ),
      ],
    );
  }

  Widget _buildInputLabel(String label) {
    return CustomInput().defaultFormInputLabal(label);
    
    
    // Text(
    //   label,
    //   style: TextStyle(
    //     fontSize: 16,
    //     fontWeight: FontWeight.w500,
    //     color: Colors.black87,
    //   ),
    // );
  }

  // void _onNext() {
  //   if (_validateForm()) {
  //     _saveFormData();
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => BaseFormMatrizPredial(
  //           geoData: widget.geoData,
  //           evaluationData: _form.toJson(),
  //         ),
  //       ),
  //     );
  //   } else {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Por favor, preencha todos os campos obrigatórios')),
  //     );
  //   }
  // }

  void _onNext() {
  if (_validateForm()) {
    _saveFormData();
    final result = _prepareEvaluationData();
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BaseFormMatrizPredial(
          initialCenter: widget.initialCenter,
          geoData: widget.geoData,
          evaluationData: result,
          selectedFeature: widget.selectedFeature,
          selectedFeatureParcel: widget.selectedFeatureParcel,
          hasBuildingCharacteristics: false,
        ),
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Por favor, preencha todos os campos obrigatórios')),
    );
  }
}

  Map<String, dynamic> _prepareEvaluationData() {
    return {
      'building_characteristics': _form.toJson(),
      'quality_factor_label': qualityFactorValue,
      'quality_factor': qualityFactorCode,
      'is_from_form': true,
    };
  }

  bool _validateForm() {
    // return true;
    return buildingTypeValue.isNotEmpty &&
        floorsAmountValue.isNotEmpty &&
        wallsMaterialValue.isNotEmpty &&
        roofMaterialValue.isNotEmpty &&
        windowFramesMaterialValue.isNotEmpty &&
        doorMaterialValue.isNotEmpty &&
        poolPresenceValue.isNotEmpty &&
        coatingMaterialValue.isNotEmpty &&
        fenceTypeValue.isNotEmpty &&
        fenceMaterialValue.isNotEmpty &&
        verandaTypeValue.isNotEmpty &&
        garagePresenceValue.isNotEmpty &&
        roadAccessibilityValue.isNotEmpty &&
        qualityFactorValue.isNotEmpty;
  }

  void _saveFormData() {
    _form.buildingType = buildingTypeCode;
  _form.floorsAmount = floorsAmountCode;
  _form.wallsMaterial = wallsMaterialCode;
  _form.roofMaterial = roofMaterialCode;
  _form.windowFramesMaterial = windowFramesMaterialCode;
  _form.doorMaterial = doorMaterialCode;
  _form.poolPresence = poolPresenceCode;
  _form.coatingMaterial = coatingMaterialCode;
  _form.fenceType = fenceTypeCode;
  _form.fenceMaterial = fenceMaterialCode;
  _form.verandaType = verandaTypeCode;
  _form.garagePresence = garagePresenceCode;
  _form.roadAccessibility = roadAccessibilityCode;
  _form.qualityFactor = qualityFactorCode;
  }

  @override
Widget build(BuildContext context) {
  double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
  return Scaffold(
    appBar: AppBar(
      title: Text('Avaliação da Propriedade'),
      actions: [
        IconButton(
          icon: Icon(Icons.save),
          onPressed: _isSaving ? null : _onNext,
          tooltip: 'Salvar e continuar',
        ),
      ],
    ),
    backgroundColor: DefaultAppTheme.bgColorPages,
    body: _isLoading
        ? Center(child: CircularProgressIndicator())
        : GestureDetector(
            onTap: _collapseAllDropdowns,
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(top: 20, left: 10, right: 10),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(7),
                    height: height * 0.78,
                    width: width * 1,
                    decoration: DefaultAppTheme().formContainerStyle(),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.selectedFeature != null)
                              Card(
                                child: ListTile(
                                  leading: Icon(Icons.info, color: DefaultAppTheme.baseOpacityColor),
                                  title: Text('Propriedade Selecionada'),
                                  subtitle: Text(
                                    widget.selectedFeature!.properties.isParcel
                                        ? 'Parcela ${widget.selectedFeature!.properties.parcelNumber}'
                                        : 'Edifício ${widget.selectedFeature!.id.substring(0, 8)}',
                                  ),
                                ),
                              ),
                            SizedBox(height: 16),
                        
                            // Tipo de Construção
                            _buildDropdownField(
                              label: 'Tipo de construção',
                              currentValue: buildingTypeValue,
                              isExpanded: isStrechedDropDown1,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown1 = !isStrechedDropDown1;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown1 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.buildingType.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.buildingType[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        buildingTypeValue = option.value;
                                        buildingTypeCode = option.code;
                                        isStrechedDropDown1 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Quantidade de Pisos
                            _buildDropdownField(
                              label: 'Quantidade de pisos',
                              currentValue: floorsAmountValue,
                              isExpanded: isStrechedDropDown2,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown2 = !isStrechedDropDown2;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown2 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.floorsAmount.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.floorsAmount[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        floorsAmountValue = option.value;
                                        floorsAmountCode = option.code;
                                        isStrechedDropDown2 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Material das Paredes
                            _buildDropdownField(
                              label: 'Material das paredes',
                              currentValue: wallsMaterialValue,
                              isExpanded: isStrechedDropDown3,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown3 = !isStrechedDropDown3;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown3 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.wallsMaterial.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.wallsMaterial[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        wallsMaterialValue = option.value;
                                        wallsMaterialCode = option.code;
                                        isStrechedDropDown3 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Material do Telhado
                            _buildDropdownField(
                              label: 'Material do telhado',
                              currentValue: roofMaterialValue,
                              isExpanded: isStrechedDropDown4,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown4 = !isStrechedDropDown4;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown4 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.roofMaterial.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.roofMaterial[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        roofMaterialValue = option.value;
                                        roofMaterialCode = option.code;
                                        isStrechedDropDown4 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Material dos Caixilhos das Janelas
                            _buildDropdownField(
                              label: 'Material dos caixilhos das janelas',
                              currentValue: windowFramesMaterialValue,
                              isExpanded: isStrechedDropDown5,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown5 = !isStrechedDropDown5;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown5 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.windowFramesMaterial.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.windowFramesMaterial[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        windowFramesMaterialValue = option.value;
                                        windowFramesMaterialCode = option.code;
                                        isStrechedDropDown5 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Material da Porta
                            _buildDropdownField(
                              label: 'Material da porta',
                              currentValue: doorMaterialValue,
                              isExpanded: isStrechedDropDown6,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown6 = !isStrechedDropDown6;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown6 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.doorMaterial.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.doorMaterial[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        doorMaterialValue = option.value;
                                        doorMaterialCode = option.code;
                                        isStrechedDropDown6 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Presença de Piscina
                            _buildDropdownField(
                              label: 'Presença de piscina',
                              currentValue: poolPresenceValue,
                              isExpanded: isStrechedDropDown7,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown7 = !isStrechedDropDown7;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown7 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.poolPresence.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.poolPresence[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        poolPresenceValue = option.value;
                                        poolPresenceCode = option.code;
                                        isStrechedDropDown7 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Material do Revestimento
                            _buildDropdownField(
                              label: 'Material do revestimento',
                              currentValue: coatingMaterialValue,
                              isExpanded: isStrechedDropDown8,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown8 = !isStrechedDropDown8;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown8 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.coatingMaterial.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.coatingMaterial[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        coatingMaterialValue = option.value;
                                        coatingMaterialCode = option.code;
                                        isStrechedDropDown8 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Tipo de Vedação
                            _buildDropdownField(
                              label: 'Tipo de vedação',
                              currentValue: fenceTypeValue,
                              isExpanded: isStrechedDropDown9,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown9 = !isStrechedDropDown9;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown9 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.fenceType.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.fenceType[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        fenceTypeValue = option.value;
                                        fenceTypeCode = option.code;
                                        isStrechedDropDown9 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Material da Vedação
                            _buildDropdownField(
                              label: 'Material da vedação',
                              currentValue: fenceMaterialValue,
                              isExpanded: isStrechedDropDown10,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown10 = !isStrechedDropDown10;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown10 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.fenceMaterial.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.fenceMaterial[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        fenceMaterialValue = option.value;
                                        fenceMaterialCode = option.code;
                                        isStrechedDropDown10 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Tipo de Varanda
                            _buildDropdownField(
                              label: 'Tipo de varanda',
                              currentValue: verandaTypeValue,
                              isExpanded: isStrechedDropDown11,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown11 = !isStrechedDropDown11;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown11 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.verandaType.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.verandaType[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        verandaTypeValue = option.value;
                                        verandaTypeCode = option.code;
                                        isStrechedDropDown11 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Presença de Garagem
                            _buildDropdownField(
                              label: 'Presença de garagem',
                              currentValue: garagePresenceValue,
                              isExpanded: isStrechedDropDown12,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown12 = !isStrechedDropDown12;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown12 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.garagePresence.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.garagePresence[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        garagePresenceValue = option.value;
                                        garagePresenceCode = option.code;
                                        isStrechedDropDown12 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Acessibilidade da Estrada
                            _buildDropdownField(
                              label: 'Acessibilidade da estrada',
                              currentValue: roadAccessibilityValue,
                              isExpanded: isStrechedDropDown13,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown13 = !isStrechedDropDown13;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown13 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.roadAccessibility.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.roadAccessibility[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        roadAccessibilityValue = option.value;
                                        roadAccessibilityCode = option.code;
                                        isStrechedDropDown13 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          // Text(
                                          //   'Pontos: ${option.points}',
                                          //   style: TextStyle(
                                          //     fontSize: 12,
                                          //     color: Colors.grey,
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                          
                            _buildDropdownField(
                              label: 'Fator de qualidade',
                              currentValue: qualityFactorValue,
                              isExpanded: isStrechedDropDown14,
                              isLoading: _isLoading,
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown14 = !isStrechedDropDown14;
                                  _collapseAllDropdowns();
                                  isStrechedDropDown14 = true;
                                });
                              },
                              listBuilder: ListView.builder(
                                itemCount: _evaluationData?.qualityFactor.length ?? 0,
                                itemBuilder: (context, index) {
                                  final option = _evaluationData!.qualityFactor[index];
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        qualityFactorValue = option.value;
                                        qualityFactorCode = option.code;
                                        isStrechedDropDown14 = false;
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(option.value),
                                          Text(
                                            'Multiplicador: ${option.multiplier}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16),
                        
                            // Campo de Observações
                            _buildInputLabel('Observações'),
                            SizedBox(height: 8),
                            TextField(
                              maxLines: 4,
                              decoration: InputDecoration(
                                hintText: 'Digite suas observações aqui...',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (value) {
                                _form.observations = value;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: height * 0.01,
                    ),
                    Container(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _onNext,
                                style: DefaultAppTheme().buttonFormStyle(),
                                child: _isSaving
                                    ? CircularProgressIndicator(color: Colors.white)
                                    : Padding(
                                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                                      child: Text('Avançar', style: DefaultAppTheme().buttonTextStyle()),
                                    ),
                              ),
                            ),
                            // SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
  );
}
}
