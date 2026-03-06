import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/beira/bairro_zone.dart';
import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:chokwe_forms/Models/commutyUnityModel.dart';
import 'package:chokwe_forms/Models/finalidade.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/post_model.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Pages/forms/matriz_predial/confirmation_page.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/Services/system/uuid.dart';
import 'package:chokwe_forms/components/AlertDialog/custom.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/dropDown/CustomSelectScrollbar.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/progress_indicator/loading_service.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BaseFormMatrizPredial extends StatefulWidget {
  final Map<String, dynamic> geoData;
  final Map<String, dynamic> evaluationData;
  final GeoFeature? selectedFeature;
  final bool hasBuildingCharacteristics;
  final GeoFeature? selectedFeatureParcel;
  final LatLng? initialCenter;

  const BaseFormMatrizPredial({
    super.key, 
    required this.geoData,
    required this.evaluationData,
    this.selectedFeature,
    this.initialCenter,
    this.selectedFeatureParcel,
    this.hasBuildingCharacteristics = false,
  });

  @override
  State<BaseFormMatrizPredial> createState() => _BaseFormMatrizPredialState();
}

enum NivelProcessual {
  temDuat,
  temLicencaConstrucao,
  temLicencaUtilizacao,
  temTituloPropriedade
}

const List<String> matolaSituacaoOptions = [
  'Concluído',
  'Ruínas',
  'Em demolição',
  'Construção paralisada',
  'Construção em curso'
];
const List<String> matolaOcupacaoOptions = [
  'Vazio',
  'Construído',
  'Abandonado',
  'Demolido'
];
const List<String> matolaPatrimonioOptions = [
  'Público',
  'Privado',
  'Religioso'
];
const List<String> matolaFinalidadeOptions = [
  'Habitação',
  'Comércio',
  'Indústria',
  'Serviços',
  'Misto',
  'Outros'
];

const List<Map<String, dynamic>> classImovel = [
  {"name":"Baixo", "code":"1"},
  {"name":"Médio", "code":"2"},
  {"name":"Alto", "code":"3"},
];

const List<String> matolaConflitosOptions = ['Sim', 'Não'];

class _BaseFormMatrizPredialState extends State<BaseFormMatrizPredial>
    with TickerProviderStateMixin {
  final formKey = GlobalKey<FormState>();
  TextEditingController immobileDateController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController docNumberController = TextEditingController();
  TextEditingController otherNamesController = TextEditingController();
  TextEditingController nuitNumberController = TextEditingController();
  TextEditingController usufrutarioController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController area_do_talhaoController = TextEditingController();
  TextEditingController areaConstruidaController = TextEditingController();
  TextEditingController bairroController = TextEditingController();
  TextEditingController strDateControlerText = TextEditingController();
  TextEditingController numberFlatsControlerText = TextEditingController();
  TextEditingController numberFloorsControlerText = TextEditingController();
  TextEditingController supplypointControlerText = TextEditingController();
  TextEditingController counterNumberControlerText = TextEditingController();
  TextEditingController activityValueTypeControler = TextEditingController();
  TextEditingController communityUnityControler = TextEditingController(text: "Selecione unidade");
  TextEditingController adminPostTextControl = TextEditingController(text: "Selecione o Posto");
  TextEditingController pagamentoIpraController = TextEditingController();
  TextEditingController observacoesMatolaController = TextEditingController();
  TextEditingController counterNumberController = TextEditingController();
  TextEditingController supplyPointController = TextEditingController();

  String? selectedSituacao = "Selecione a situação";
  String? selectedOcupacao = "Selecione Ocupação";
  String? selectedPatrimonio = "Selecione Patrimônio";
  String? selectedFinalidadeMatola = "Selecione Finalidade";
  String? selectedConflitos = "Selecione Conflitos";

  Map<NivelProcessual, bool> nivelProcessualStatus = {
    NivelProcessual.temDuat: false,
    NivelProcessual.temLicencaConstrucao: false,
    NivelProcessual.temLicencaUtilizacao: false,
    NivelProcessual.temTituloPropriedade: false,
  };

  XFile? imagemDocumentoMatola;

  AnimationController? _animationController;
  List<Widget> trackLocationWidgetList = [
    Container(
      padding: const EdgeInsets.all(8.0),
      decoration: DefaultAppTheme().infoDescriptionContainerStyle(),
      child: Center(
        child: Icon(Ionicons.location),
      ),
    )
  ];

  List<FinalidadeModel> finalidadeList = [];
  List<CommunityUnity> communityUnityList = [];
  List<MunicipioModel> municipioModel = [];
  List<BairroModel> bairroModel = [];
  List<ProvinceModel> provinceList = [];

  List<String> bairroList = [];
  final List<bool> _selectedTypeStipulatedValue = <bool>[true, false];
  bool isStrechedDropDown = false;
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
  bool savedSuccess = false;
  bool savedError = false;
  bool loading = false;
  bool confimationPage = false;
  bool assetsLoading = false;
  bool bairroLoading = false;
  bool muniLoading = false;
  bool vertical = false;
  bool isCalculatedTypeStipulatedValue = false;
  bool provinceLoading = false;
  bool loadMapData = false;
  bool loadMapDataBuilding = false;
  bool currentLocationLoading = false;
  bool isNotWasteland = true;
  bool adminPostLoading = false;
  bool communityUnityLoading = false;
  bool zoneBairroLoading = false;

  int? groupValue;
  int? groupValue1;
  int? groupValue2;
  int? groupValue3;
  int markerId = 1;
  int markerIdBuilding = 1;
  double locationLat = 0;
  double locationLog = 0;
  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String bairroTextControl = 'Selecione o bairro';
  String purposeRopertyControllerText = 'Selecione Finalidade';
  String classImovelControllerText = 'Selecione a Classe';
  String zoneBairroControllerText = 'Selecione a Zona';
  String classImovelControllerTextValue = '';
  String purposeRopertyControllerTextValue = '';
  String groupValueMunCode = '';
  String groupValueProvinceCode = '';
  String groupValueZoneBairroCode = '';
  String stringTypeStipulatedID = '0';
  String stringTypeStipulatedValue = 'Calculado';
  String registeredNumber = '';
  String adminPostValueCode = "";
  String typeConstructionValueCode = "Selecione o tipo de construção";
  String communityUnityValueCode = "";
  String agentMunCode = "";

  List<Map<String, dynamic>> loactionTest = [];
  List<List<dynamic>> loactionTestList = [];
  List<List<dynamic>> loactionTestListLandCalcArea = [];
  List<List<dynamic>> loactionTestListBuildCalcArea = [];
  List<List<dynamic>> loactionTestListBuilding = [];
  List<LatLng> lstLandlocation = [];
  List<LatLng> lstLandlocationBuilding = [];

  List<Marker> markers = [];
  List<Marker> markersBuilding = [];

  final Completer<GoogleMapController> _controller = Completer();
  final Completer<GoogleMapController> _controllerBuilding = Completer();

  late ImagePicker _picker;
  XFile? image;
  bool isImage = false;
  String _character = 'Sim';

  Image? mapImage;
  File? imageSatelite;

  List<PostoModel> adminPostList = [];
  PostoModel? selectedAdminPost;
  List<ZonaBairro> zoneBairro = [];


  List<String> typeConstructionList = [
    'Horizontal',
    "Vertical",
  ];

  @override
  void initState() {
    getAdminPost();
    _picker = ImagePicker();
    getProvinceAssets();
    getAssets();
    _animationController = BottomSheet.createAnimationController(this);
    _animationController!.duration = Duration(milliseconds: 500);
    
    _initializeEvaluationData();
    
    super.initState();
  }

  void _initializeEvaluationData() {
    if (widget.geoData.isNotEmpty) {
      setState(() {
        if (widget.geoData['parcels'] != null) {
          try {
            final parcelsJson = widget.geoData['parcels'];
            if (parcelsJson is Map && parcelsJson['features'] is List && parcelsJson['features'].isNotEmpty) {
              final firstParcel = parcelsJson['features'][0];
              if (firstParcel['properties'] != null && firstParcel['properties']['area'] != null) {
                area_do_talhaoController.text = firstParcel['properties']['area'].toStringAsFixed(2);
              }
            }
          } catch (e) {
            print('Erro ao extrair área do terreno: $e');
          }
        }

        if (widget.geoData['geojson_building'] != null) {
          try {
            final buildingsJson = widget.geoData['geojson_building'];
            if (buildingsJson is Map && buildingsJson['features'] is List && buildingsJson['features'].isNotEmpty) {
              final firstBuilding = buildingsJson['features'][0];
              if (firstBuilding['properties'] != null && firstBuilding['properties']['area'] != null) {
                areaConstruidaController.text = firstBuilding['properties']['area'].toStringAsFixed(2);
              }
            }
          } catch (e) {
            print('Erro ao extrair área construída: $e');
          }
        }

        if (widget.geoData['polygons_data'] != null) {
          List<List<dynamic>> apiPolygons = widget.geoData['polygons_data'][0];
          loactionTestList = [apiPolygons];
          
          lstLandlocation = apiPolygons.map((point) => 
            LatLng(point[1] as double, point[0] as double)
          ).toList();
        }

        if (widget.geoData['latitude'] != null && widget.geoData['longitude'] != null) {
          locationLat = double.tryParse(widget.geoData['latitude'].toString()) ?? 0;
          locationLog = double.tryParse(widget.geoData['longitude'].toString()) ?? 0;
        }
      });
    }

    // Preencher dados da avaliação se existirem
    if (widget.evaluationData.isNotEmpty) {
      setState(() {
        // Se veio da API com características do building
        if (widget.hasBuildingCharacteristics && widget.evaluationData['building_characteristics'] != null) {
          final characteristics = widget.evaluationData['building_characteristics'];
          
          // Preencher automaticamente a classe do imóvel baseado no quality_factor_label
          if (characteristics['quality_factor_label'] != null) {
            _autoFillClassImovel(characteristics['quality_factor_label'].toString());
          }
          
          // Preencher outros campos se disponíveis
          if (characteristics['construction_year'] != null) {
            strDateControlerText.text = characteristics['construction_year'].toString();
          }
          
          if (characteristics['building_type'] != null) {
            typeConstructionValueCode = _mapBuildingType(characteristics['building_type']);
          }

          // Preencher qualidade se disponível
          if (characteristics['quality_factor'] != null) {
            // Pode ser usado para validações adicionais
          }
        } 
        // Se veio do formulário de avaliação
        else if (widget.evaluationData['is_from_form'] == true) {
          // Preencher classe do imóvel baseado no quality_factor_label do formulário
          if (widget.evaluationData['quality_factor_label'] != null) {
            _autoFillClassImovel(widget.evaluationData['quality_factor_label'].toString());
          }
          
          // Preencher outros dados do formulário
          if (widget.evaluationData['building_characteristics'] != null) {
            final formData = widget.evaluationData['building_characteristics'];
            // Preencher campos específicos do formulário se necessário
            if (formData['buildingType'] != null) {
              typeConstructionValueCode = formData['buildingType'].toString();
            }
            if (formData['floorsAmount'] != null) {
              numberFloorsControlerText.text = formData['floorsAmount'].toString();
            }
          }
        }
        
        // Preencher campos comuns
        if (widget.evaluationData['bairro'] != null) {
          bairroTextControl = widget.evaluationData['bairro'].toString();
          bairroController.text = widget.evaluationData['bairro'].toString();
        }
        
        if (widget.evaluationData['finalidade'] != null) {
          purposeRopertyControllerText = widget.evaluationData['finalidade'].toString();
          purposeRopertyControllerTextValue = widget.evaluationData['finalidade'].toString();
        }
        
        if (widget.evaluationData['tipo_construcao'] != null) {
          typeConstructionValueCode = widget.evaluationData['tipo_construcao'].toString();
        }
        
        if (widget.evaluationData['numero_de_pisos'] != null) {
          numberFloorsControlerText.text = widget.evaluationData['numero_de_pisos'].toString();
        }
        
        if (widget.evaluationData['numero_de_flats'] != null) {
          numberFlatsControlerText.text = widget.evaluationData['numero_de_flats'].toString();
        }
        
        if (widget.evaluationData['ano_construcao'] != null) {
          strDateControlerText.text = widget.evaluationData['ano_construcao'].toString();
        }
      });
    }
  }

  void _autoFillClassImovel(String qualityFactorLabel) {
    // Mapear quality_factor_label para classe do imóvel
    switch (qualityFactorLabel.toLowerCase()) {
      case 'baixo':
        classImovelControllerText = 'Baixo';
        classImovelControllerTextValue = '1';
        break;
      case 'médio':
      case 'medio':
        classImovelControllerText = 'Médio';
        classImovelControllerTextValue = '2';
        break;
      case 'alto':
        classImovelControllerText = 'Alto';
        classImovelControllerTextValue = '3';
        break;
      default:
        classImovelControllerText = 'Médio'; // padrão
        classImovelControllerTextValue = '2';
    }
  }

  String _mapBuildingType(int? buildingType) {
    switch (buildingType) {
      case 1:
        return 'Residencial';
      case 2:
        return 'Comercial';
      case 3:
        return 'Industrial';
      default:
        return 'Horizontal';
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.matrizPredialTitle),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(top: 35, left: 10, right: 10),
          child: Column(children: [
            
            
            Container(
              padding: EdgeInsets.all(7),
              height: height * 0.70,
              width: width * 1,
              decoration: DefaultAppTheme().formContainerStyle(),
              child: SingleChildScrollView(
                child: savedError
                    ? _buildErrorScreen(height)
                    : savedSuccess
                        ? _buildSuccessScreen(height)
                        : confimationPage
                            ? Center(child: Text("Redirecionando para Confirmação..."))
                            : _buildForm(height, width),
              ),
            ),
            SizedBox(
              height: height * 0.05,
            ),
            if (!savedSuccess && !savedError && !confimationPage)
              SizedBox(
                width: width * 0.8,
                child: ElevatedButton.icon(
                  icon: const SizedBox.shrink(),
                  style: DefaultAppTheme().buttonFormStyle(),
                  label: Padding(
                    padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: loading
                        ? LoadingIndicator.simpleLoading()
                        : Text(
                            "Continuar",
                            style: DefaultAppTheme().buttonTextStyle(),
                          ),
                  ),
                  onPressed: loading ? null : _handleContinue,
                ),
              ),
            SizedBox(
              height: height * 0.05,
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildErrorScreen(double height) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'lib/components/assets/icons/erroricon.png',
              height: 120,
            ),
            const SizedBox(height: 30),
            Text(
              "Não foi possível submeter os seus dados",
              style: DefaultAppTheme().titleTextSizedStyle(18.0),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Por favor, tente novamente.",
              style: DefaultAppTheme().descriptionSizedTextStyle(15.0),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  savedError = false;
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text("Fechar"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessScreen(double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: height * 0.15,
        ),
        Image.asset(
          'lib/components/assets/icons/done_icon.png',
          height: 200,
        ),
        Text(
          "Formulário submetido com sucesso",
          style: DefaultAppTheme().descriptionSizedTextStyle(15.0),
          textAlign: TextAlign.center,
        ),
        if (agentMunCode == "40" && registeredNumber.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Código de Residência $registeredNumber",
              style: DefaultAppTheme().formInputTextSizedStyle(16.0),
              textAlign: TextAlign.center,
            ),
          ),
        SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (route) => false),
          child: Text("Painel inicial"),
           style: ElevatedButton.styleFrom(
            backgroundColor: DefaultAppTheme.baseColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
            textStyle: const TextStyle(fontSize: 15,  fontWeight: FontWeight.w600),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildForm(double height, double width) {
    return Form(
      key: formKey,
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // if (widget.selectedFeature != null)
            //   _buildPropertyInfo(),
            _buildPropertyInfo(),
            _buildDropdownField(
              label: 'Posto administrativo',
              currentValue: adminPostTextControl.text,
              isExpanded: isStrechedDropDown,
              isLoading: adminPostLoading,
              onTap: () {
                setState(() {
                  isStrechedDropDown = !isStrechedDropDown;
                  _collapseOtherDropdowns('isStrechedDropDown');
                });
              },
              listBuilder: ListView.builder(
                itemCount: adminPostList.length,
                itemBuilder: (context, index) {
                  PostoModel adminPost = adminPostList[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        groupValue = index;
                        adminPostTextControl.text = adminPost.nomePosto.toString();
                        adminPostValueCode = adminPost.id.toString();
                        isStrechedDropDown = false;
                      });
                      getBairros(adminPost.id.toString());
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(adminPost.nomePosto.toString()),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: height * 0.01),

            _buildDropdownField(
              label: 'Bairro',
              currentValue: bairroTextControl,
              isExpanded: isStrechedDropDown1,
              isLoading: bairroLoading,
              onTap: () {
                if (adminPostValueCode.isNotEmpty) {
                  setState(() {
                    isStrechedDropDown1 = !isStrechedDropDown1;
                    _collapseOtherDropdowns('isStrechedDropDown1');
                  });
                } else {
                  showSnackBar(CustomSnackBar()
                      .errorSnackBar('Selecione primeiro o posto administrativo'));
                }
              },
              listBuilder: ListView.builder(
                itemCount: bairroModel.length,
                itemBuilder: (context, index) {
                  BairroModel bairro = bairroModel[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        groupValue1 = index;
                        bairroTextControl = bairro.nomeBairro.toString();
                        bairroController.text = bairro.bairroId.toString();
                        isStrechedDropDown1 = false;
                      });
                      getBairroZone(bairro.bairroId);
                      if (agentMunCode == "16") {
                        getCommunityUnityByBairro(bairro.nomeBairro.toString());
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(bairro.nomeBairro.toString()),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: height * 0.01),

            _buildDropdownField(
              label: 'Zona',
              currentValue: zoneBairroControllerText,
              isExpanded: isStrechedDropDown14,
              isLoading: zoneBairroLoading,
              onTap: () {
                if (bairroController.text.isNotEmpty) {
                  setState(() {
                    isStrechedDropDown14 = !isStrechedDropDown14;
                    _collapseOtherDropdowns('isStrechedDropDown14');
                  });
                } else {
                  showSnackBar(CustomSnackBar()
                      .errorSnackBar('Selecione primeiro o bairro'));
                }
              },
              listBuilder: ListView.builder(
                itemCount: zoneBairro.length,
                itemBuilder: (context, index) {
                  ZonaBairro zone = zoneBairro[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        groupValue1 = index;
                        zoneBairroControllerText = zone.nomeUnidade.toString();
                        groupValueZoneBairroCode = zone.id.toString();
                        isStrechedDropDown14 = false;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(zone.nomeUnidade.toString()),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: height * 0.01),

            _buildDropdownField(
              label: 'Finalidade',
              currentValue: purposeRopertyControllerText,
              isExpanded: isStrechedDropDown5,
              isLoading: assetsLoading,
              onTap: () {
                setState(() {
                  isStrechedDropDown5 = !isStrechedDropDown5;
                  _collapseOtherDropdowns('isStrechedDropDown5');
                });
              },
              listBuilder: ListView.builder(
                itemCount: finalidadeList.length,
                itemBuilder: (context, index) {
                  FinalidadeModel finalidade = finalidadeList[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        groupValue2 = index;
                        purposeRopertyControllerText = finalidade.description.toString();
                        purposeRopertyControllerTextValue = finalidade.description.toString();
                        isStrechedDropDown5 = false;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(finalidade.description.toString()),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: height * 0.01),

            _buildDropdownField(
              label: 'Classe do imóvel',
              currentValue: classImovelControllerText,
              isExpanded: isStrechedDropDown13,
              isLoading: assetsLoading,
              onTap: () {
                setState(() {
                  isStrechedDropDown13 = !isStrechedDropDown13;
                  _collapseOtherDropdowns('isStrechedDropDown13');
                });
              },
              listBuilder: ListView.builder(
                itemCount: classImovel.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> class_im = classImovel[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        groupValue2 = index;
                        classImovelControllerText = class_im["name"].toString();
                        classImovelControllerTextValue = class_im["code"].toString();
                        isStrechedDropDown13 = false;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(class_im["name"].toString()),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: height * 0.01),

            _buildDropdownField(
              label: 'Tipo de construção',
              currentValue: typeConstructionValueCode,
              isExpanded: isStrechedDropDown6,
              isLoading: assetsLoading,
              onTap: () {
                setState(() {
                  isStrechedDropDown6 = !isStrechedDropDown6;
                  _collapseOtherDropdowns('isStrechedDropDown6');
                });
              },
              listBuilder: ListView.builder(
                itemCount: typeConstructionList.length,
                itemBuilder: (context, index) {
                  String typeConstruction = typeConstructionList[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        groupValue2 = index;
                        typeConstructionValueCode = typeConstruction;
                        isStrechedDropDown6 = false;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(typeConstruction),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: height * 0.01),

            _buildTypeConstrutionOption(height, width),
            SizedBox(height: height * 0.01),

            // _buildAreaFields(height, width),
            // SizedBox(height: height * 0.01),

            if (agentMunCode == "16") _buildNampulaFields(height, width),
            SizedBox(height: height * 0.01),

            if (isNotWasteland)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomInput().defaultFormInputLabal('Ano de construção'),
                  SizedBox(height: height * 0.003),
                  CustomInput().defaultFormInput(
                    height,
                    width,
                    strDateControlerText,
                    'number',
                    4,
                  ),
                  SizedBox(height: height * 0.01),
                  _buildTipoValorField(height),
                  SizedBox(height: height * 0.01),
                ],
              ),

            if (agentMunCode == "40") _buildMatolaFields(height, width),

            _buildImagePickerField(height, width),
            SizedBox(height: height * 0.02),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyInfo() {
  String dataOriginText = "Origem: ";
  if (widget.hasBuildingCharacteristics) {
    dataOriginText += "Características do Edifício";
  } else if (widget.selectedFeatureParcel != null) {
    dataOriginText += "Dados da Parcela";
  } else if (widget.selectedFeature != null) {
    dataOriginText += "Dados do Edifício";
  } else {
    dataOriginText = "Nenhuma Propriedade Selecionada";
  }

  Color backgroundColor = widget.hasBuildingCharacteristics ? Colors.green[50]! : Colors.blue[50]!;
  Color borderColor = widget.hasBuildingCharacteristics ? Colors.green[200]! : Colors.blue[200]!;
  Color mainTextColor = widget.hasBuildingCharacteristics ? Colors.green[700]! : Colors.blue[700]!;
  IconData mainIcon = widget.hasBuildingCharacteristics ? Icons.check_circle : Icons.info_outline;
  
  String propertyIdentifier = '';
  if (widget.selectedFeature != null) {
    propertyIdentifier = "Edifício ID: ${widget.selectedFeature!.id.substring(0, 8)}";
  }
  if (widget.selectedFeatureParcel != null) {
    propertyIdentifier += (propertyIdentifier.isEmpty ? "" : " | ") + 
                          "Parcela Nº: ${widget.selectedFeatureParcel!.properties.parcelNumber ?? 'N/A'}";
  }

  if (propertyIdentifier.isEmpty && !widget.hasBuildingCharacteristics) {
    return Container();
  }
  
  return Container(
    padding: const EdgeInsets.all(10), 
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: borderColor),
      boxShadow: [
        BoxShadow(
          color: mainTextColor.withOpacity(0.1),
          blurRadius: 3,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(mainIcon, color: mainTextColor, size: 20),
        const SizedBox(width: 8),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (propertyIdentifier.isNotEmpty)
                Text(
                  propertyIdentifier,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: mainTextColor,
                    fontSize: 14, 
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              
              Text(
                dataOriginText,
                style: TextStyle(
                  color: mainTextColor.withOpacity(0.8),
                  fontSize: 12,
                  fontStyle: widget.hasBuildingCharacteristics ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

  Widget _buildAreaFields(double height, double width) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomInput().defaultFormInputLabal('Área do Terreno (m²)'),
              SizedBox(height: height * 0.003),
              Container(
                height: height * 0.06,
                padding: EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: DefaultAppTheme.bgInputColor.withOpacity(0.6),
                ),
                child: Center(
                  child: Text(
                    area_do_talhaoController.text.isEmpty ? '0.00 m²' : '${area_do_talhaoController.text} m²',
                    style: DefaultAppTheme().formInputTextStyle(),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomInput().defaultFormInputLabal('Área Construída (m²)'),
              SizedBox(height: height * 0.003),
              Container(
                height: height * 0.06,
                padding: EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: DefaultAppTheme.bgInputColor.withOpacity(0.6),
                ),
                child: Center(
                  child: Text(
                    areaConstruidaController.text.isEmpty ? '0.00 m²' : '${areaConstruidaController.text} m²',
                    style: DefaultAppTheme().formInputTextStyle(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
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
        CustomInput().defaultFormInputLabal(isLoading ? 'Carregando $label...' : label),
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

  void _collapseOtherDropdowns(String currentDropdown) {
    setState(() {
      isStrechedDropDown = currentDropdown == 'isStrechedDropDown' ? isStrechedDropDown : false;
      isStrechedDropDown1 = currentDropdown == 'isStrechedDropDown1' ? isStrechedDropDown1 : false;
      isStrechedDropDown5 = currentDropdown == 'isStrechedDropDown5' ? isStrechedDropDown5 : false;
      isStrechedDropDown6 = currentDropdown == 'isStrechedDropDown6' ? isStrechedDropDown6 : false;
      isStrechedDropDown13 = currentDropdown == 'isStrechedDropDown13' ? isStrechedDropDown13 : false;
      isStrechedDropDown7 = currentDropdown == 'isStrechedDropDown7' ? isStrechedDropDown7 : false;
      isStrechedDropDown8 = currentDropdown == 'isStrechedDropDown8' ? isStrechedDropDown8 : false;
      isStrechedDropDown9 = currentDropdown == 'isStrechedDropDown9' ? isStrechedDropDown9 : false;
      isStrechedDropDown10 = currentDropdown == 'isStrechedDropDown10' ? isStrechedDropDown10 : false;
      isStrechedDropDown11 = currentDropdown == 'isStrechedDropDown11' ? isStrechedDropDown11 : false;
      isStrechedDropDown12 = currentDropdown == 'isStrechedDropDown12' ? isStrechedDropDown12 : false;
      isStrechedDropDown14 = currentDropdown == 'isStrechedDropDown14' ? isStrechedDropDown14 : false;
    });
  }

  Widget _buildTypeConstrutionOption(double height, double width) {
    return (typeConstructionValueCode == "Vertical") ? Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomInput().defaultFormInputLabal('Nº de pisos'),
              SizedBox(height: height * 0.003),
              CustomInput().defaultFormInput(
                height,
                width,
                numberFloorsControlerText,
                'number',
                10,
              ),
            ],
          ),
        ),
        const SizedBox(width: 4,),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomInput().defaultFormInputLabal('Nº de flats'),
              SizedBox(height: height * 0.003),
              CustomInput().defaultFormInput(
                height,
                width,
                numberFlatsControlerText,
                'number',
                10,
              ),
            ],
          ),
        ),
      ],
    ) : const SizedBox.shrink();
  }

  Widget _buildTipoValorField(double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomInput().defaultFormInputLabal('Tipo de valor de actividade'),
        SizedBox(height: height * 0.003),
        ToggleButtons(
          direction: vertical ? Axis.vertical : Axis.horizontal,
          onPressed: (int index) {
            setState(() {
              for (int i = 0; i < _selectedTypeStipulatedValue.length; i++) {
                _selectedTypeStipulatedValue[i] = i == index;
              }
              isCalculatedTypeStipulatedValue = _selectedTypeStipulatedValue[1];
              stringTypeStipulatedValue = _selectedTypeStipulatedValue[0] ? 'Calculado' : 'Estipulado';
            });
          },
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          selectedBorderColor: DefaultAppTheme.baseColor,
          selectedColor: Colors.white,
          fillColor: DefaultAppTheme.baseColor,
          color: DefaultAppTheme.baseColor,
          constraints: BoxConstraints(
            minHeight: height * 0.04,
            minWidth: 80,
          ),
          isSelected: _selectedTypeStipulatedValue,
          children: [
            Text('Calculado'),
            Text('Estipulado'),
          ],
        ),
        if (isCalculatedTypeStipulatedValue)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: CustomInput().defaultFormInput(
              height,
              MediaQuery.of(context).size.width,
              activityValueTypeControler,
              'number',
              8,
            ),
          ),
      ],
    );
  }

  Widget _buildImagePickerField(double height, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomInput().defaultFormInputLabal('Foto do Terreno/Casa'),
        SizedBox(height: height * 0.003),
        Container(
          height: height * 0.2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: DefaultAppTheme.bgInputColor),
          ),
          child: isImage && image != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(image!.path),
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            image = null;
                            isImage = false;
                          });
                        },
                        child: CircleAvatar(
                          backgroundColor: Colors.red.withOpacity(0.7),
                          child: Icon(Ionicons.close, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: InkWell(
                    onTap: () async {
                      final XFile? pickedFile = await _picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 50,
                      );
                      if (pickedFile != null) {
                        setState(() {
                          image = pickedFile;
                          isImage = true;
                        });
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Ionicons.camera_outline,
                            size: 40, color: DefaultAppTheme.baseColor),
                        Text('Tirar Foto',
                            style: TextStyle(color: DefaultAppTheme.baseColor)),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildNampulaFields(double height, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDropdownField(
          label: 'Unidade comunal',
          currentValue: communityUnityControler.text,
          isExpanded: isStrechedDropDown7,
          isLoading: communityUnityLoading,
          onTap: () {
            setState(() {
              isStrechedDropDown7 = !isStrechedDropDown7;
              _collapseOtherDropdowns('isStrechedDropDown7');
            });
          },
          listBuilder: ListView.builder(
            itemCount: communityUnityList.length,
            itemBuilder: (context, index) {
              CommunityUnity communityUnity = communityUnityList[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    groupValue2 = index;
                    communityUnityControler.text = communityUnity.nomeUnidade;
                    communityUnityValueCode = communityUnity.id;
                    isStrechedDropDown7 = false;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(communityUnity.nomeUnidade),
                ),
              );
            },
          ),
        ),
        SizedBox(height: height * 0.01),
        CustomInput().defaultFormInputLabal('Número de contador de energia'),
        SizedBox(height: height * 0.003),
        CustomInput().defaultFormInput(
          height,
          width,
          counterNumberController,
          'number',
          25,
        ),
        SizedBox(height: height * 0.01),
        CustomInput().defaultFormInputLabal('Ponto de fornecimento'),
        SizedBox(height: height * 0.003),
        CustomInput().defaultFormInput(
          height,
          width,
          supplyPointController,
          'number',
          25,
        ),
      ],
    );
  }

  Widget _buildMatolaFields(double height, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildNivelProcessualField(height),
        SizedBox(height: height * 0.01),

        CustomInput().defaultFormInputLabal('Último ano de pagamento de IPRA (ANO)'),
        SizedBox(height: height * 0.003),
        CustomInput().defaultFormInput(
          height,
          width,
          pagamentoIpraController,
          'number',
          4,
        ),
        SizedBox(height: height * 0.01),

        _buildDocumentImagePickerField(height, width),
        SizedBox(height: height * 0.01),

        _buildDropdownField(
          label: 'Situação',
          currentValue: selectedSituacao!,
          isExpanded: isStrechedDropDown8,
          isLoading: false,
          onTap: () {
            setState(() {
              isStrechedDropDown8 = !isStrechedDropDown8;
              _collapseOtherDropdowns('isStrechedDropDown8');
            });
          },
          listBuilder: ListView.builder(
            itemCount: matolaSituacaoOptions.length,
            itemBuilder: (context, index) {
              String matolaSituacao = matolaSituacaoOptions[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    groupValue = index;
                    selectedSituacao = matolaSituacao;
                    isStrechedDropDown8 = false;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(matolaSituacao),
                ),
              );
            },
          ),
        ),
        SizedBox(height: height * 0.01),

        _buildDropdownField(
          label: 'Ocupação',
          currentValue: selectedOcupacao!,
          isExpanded: isStrechedDropDown9,
          isLoading: false,
          onTap: () {
            setState(() {
              isStrechedDropDown9 = !isStrechedDropDown9;
              _collapseOtherDropdowns('isStrechedDropDown9');
            });
          },
          listBuilder: ListView.builder(
            itemCount: matolaOcupacaoOptions.length,
            itemBuilder: (context, index) {
              String matolaOcupacao = matolaOcupacaoOptions[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    groupValue = index;
                    selectedOcupacao = matolaOcupacao;
                    isStrechedDropDown9 = false;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(matolaOcupacao),
                ),
              );
            },
          ),
        ),
        SizedBox(height: height * 0.01),

        _buildDropdownField(
          label: 'Patrimônio',
          currentValue: selectedPatrimonio!,
          isExpanded: isStrechedDropDown10,
          isLoading: false,
          onTap: () {
            setState(() {
              isStrechedDropDown10 = !isStrechedDropDown10;
              _collapseOtherDropdowns('isStrechedDropDown10');
            });
          },
          listBuilder: ListView.builder(
            itemCount: matolaPatrimonioOptions.length,
            itemBuilder: (context, index) {
              String matolaPatrimonio = matolaPatrimonioOptions[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    groupValue = index;
                    selectedPatrimonio = matolaPatrimonio;
                    isStrechedDropDown10 = false;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(matolaPatrimonio),
                ),
              );
            },
          ),
        ),
        SizedBox(height: height * 0.01),

        _buildDropdownField(
          label: 'Finalidade (Matola)',
          currentValue: selectedFinalidadeMatola!,
          isExpanded: isStrechedDropDown11,
          isLoading: false,
          onTap: () {
            setState(() {
              isStrechedDropDown11 = !isStrechedDropDown11;
              _collapseOtherDropdowns('isStrechedDropDown11');
            });
          },
          listBuilder: ListView.builder(
            itemCount: matolaFinalidadeOptions.length,
            itemBuilder: (context, index) {
              String matolaFinalidade = matolaFinalidadeOptions[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    groupValue = index;
                    selectedFinalidadeMatola = matolaFinalidade;
                    isStrechedDropDown11 = false;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(matolaFinalidade),
                ),
              );
            },
          ),
        ),
        SizedBox(height: height * 0.01),

        _buildDropdownField(
          label: 'Conflitos',
          currentValue: selectedConflitos!,
          isExpanded: isStrechedDropDown12,
          isLoading: false,
          onTap: () {
            setState(() {
              isStrechedDropDown12 = !isStrechedDropDown12;
              _collapseOtherDropdowns('isStrechedDropDown12');
            });
          },
          listBuilder: ListView.builder(
            itemCount: matolaConflitosOptions.length,
            itemBuilder: (context, index) {
              String matolaConflitos = matolaConflitosOptions[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    groupValue = index;
                    selectedConflitos = matolaConflitos;
                    isStrechedDropDown12 = false;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(matolaConflitos),
                ),
              );
            },
          ),
        ),
        SizedBox(height: height * 0.01),

        CustomInput().defaultFormInputLabal('Observações (Matola)'),
        SizedBox(height: height * 0.003),
        CustomInput().defaultFormInput(
          height,
          width,
          observacoesMatolaController,
          'text',
          10,
        ),
        SizedBox(height: height * 0.01),
      ],
    );
  }

  Widget _buildNivelProcessualField(double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomInput().defaultFormInputLabal('Nível Processual'),
        SizedBox(height: height * 0.003),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: nivelProcessualStatus.keys.map((key) {
            String label = '';
            switch (key) {
              case NivelProcessual.temDuat:
                label = 'Tem DUAT';
                break;
              case NivelProcessual.temLicencaConstrucao:
                label = 'Tem Licença de Construção';
                break;
              case NivelProcessual.temLicencaUtilizacao:
                label = 'Tem Licença de Utilização';
                break;
              case NivelProcessual.temTituloPropriedade:
                label = 'Tem Título de Propriedade';
                break;
            }
            return ChoiceChip(
              label: Text(label),
              selected: nivelProcessualStatus[key]!,
              onSelected: (selected) {
                setState(() {
                  nivelProcessualStatus[key] = selected;
                });
              },
              selectedColor: DefaultAppTheme.baseColor.withOpacity(0.8),
              labelStyle: TextStyle(
                color: nivelProcessualStatus[key]! ? Colors.white : Colors.black,
              ),
              backgroundColor: DefaultAppTheme.bgInputColor,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDocumentImagePickerField(double height, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomInput().defaultFormInputLabal('Imagem do Documento'),
        SizedBox(height: height * 0.003),
        Container(
          height: height * 0.2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: DefaultAppTheme.bgInputColor),
          ),
          child: imagemDocumentoMatola != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(imagemDocumentoMatola!.path),
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            imagemDocumentoMatola = null;
                          });
                        },
                        child: CircleAvatar(
                          backgroundColor: Colors.red.withOpacity(0.7),
                          child: Icon(Ionicons.close, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                )
              : Center(
                  child: InkWell(
                    onTap: () async {
                      final XFile? pickedFile = await _picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 50,
                      );
                      if (pickedFile != null) {
                        setState(() {
                          imagemDocumentoMatola = pickedFile;
                        });
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Ionicons.document_text_outline,
                            size: 40, color: DefaultAppTheme.baseColor),
                        Text('Tirar Foto do Documento',
                            style: TextStyle(color: DefaultAppTheme.baseColor)),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  void _handleContinue() async {
    if (formKey.currentState!.validate()) {
      if (validateFormFields()) {
        _navigateToConfirmationPage();
      }
    }
  }

  Map<String, dynamic> _collectFormData() {
    Map<String, dynamic> data = {
      'bairro': bairroTextControl,
      'area_terreno': area_do_talhaoController.text,
      'area_construida': areaConstruidaController.text,
      'finalidade': purposeRopertyControllerTextValue,
      'ano_construcao': strDateControlerText.text,
      'tipo_valor': stringTypeStipulatedValue,
      'valor_estipulado': activityValueTypeControler.text,
      'latitude': locationLat.toStringAsFixed(4),
      'longitude': locationLog.toStringAsFixed(4),
      'numero_de_pisos': numberFloorsControlerText.text,
      'numero_de_flats': numberFlatsControlerText.text,
      'numero_do_contador': counterNumberController.text,
      'numero_pf': supplyPointController.text,
      'unidade_id': communityUnityValueCode,
      'tipo_construcao': typeConstructionValueCode,
      'classe_imovel': classImovelControllerTextValue,
      'imagem_terreno_path': image?.path ?? 'N/A',
      'has_building_characteristics': widget.hasBuildingCharacteristics,
      'geo_data': widget.geoData,
      'evaluation_data': widget.evaluationData,
    };

    // Incluir características do building se vieram da API
    if (widget.hasBuildingCharacteristics && widget.evaluationData['building_characteristics'] != null) {
      data['building_characteristics'] = widget.evaluationData['building_characteristics'];
    }

    if (agentMunCode == "40") {
      data.addAll({
        'tem_duat': nivelProcessualStatus[NivelProcessual.temDuat]! ? 'Sim' : 'Não',
        'tem_licenca_construcao': nivelProcessualStatus[NivelProcessual.temLicencaConstrucao]! ? 'Sim' : 'Não',
        'tem_licenca_utilizacao': nivelProcessualStatus[NivelProcessual.temLicencaUtilizacao]! ? 'Sim' : 'Não',
        'tem_titulo_propriedade': nivelProcessualStatus[NivelProcessual.temTituloPropriedade]! ? 'Sim' : 'Não',
        'pagamento_ipra': pagamentoIpraController.text,
        'imagem_documento_path': imagemDocumentoMatola?.path ?? 'N/A',
        'situacao': selectedSituacao ?? 'N/A',
        'ocupacao': selectedOcupacao ?? 'N/A',
        'patrimonio': selectedPatrimonio ?? 'N/A',
        'finalidade_matola': selectedFinalidadeMatola ?? 'N/A',
        'conflitos': selectedConflitos ?? 'N/A',
        'observacoes_matola': observacoesMatolaController.text,
      });
    }
    return data;
  }

  void _navigateToConfirmationPage() {
    Map<String, dynamic> data = _collectFormData();

    data.addAll({
      'landPolygons': widget.geoData,
      'buildingPolygons': loactionTestListBuilding,
      'area_talhao': area_do_talhaoController.text,
      'area_construida': areaConstruidaController.text,
    });

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ConfirmationPage(
          initialLocationCenter: widget.initialCenter,
          selectedFeatureParcel: widget.selectedFeatureParcel,
          formData: data,
          onConfirm: () {
            sendFormData();
          },
          onBack: () {
            Navigator.pop(context);
          }
        ),
      ),
    );
  }

  Future<void> sendFormData() async {
    if (image == null) {
      showSnackBar(CustomSnackBar().errorSnackBar('Por favor, tire a foto do terreno/casa.'));
      return;
    }
    LoadingService().show(context);
    setState(() {
      loading = true;
      savedSuccess = false;
      savedError = false;
    });

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? nic = prefs.getString(PreferencesKeys.userNic);
      String? agente = prefs.getString(PreferencesKeys.stmUserId);
      int? formVersion = prefs.getInt(PreferencesKeys.matrizPredialFormVersionKey);

      if (nic == null || agente == null || formVersion == null) {
        throw Exception("Dados de sessão incompletos.");
      }

      Map<String, dynamic> dataMap = {
        "anexo_img": await MultipartFile.fromFile(image!.path, filename: image!.name),
        "form_id": MultipartFile.fromString(UUIDService().formID(formVersion)),
        "valor_estipulado": MultipartFile.fromString(activityValueTypeControler.text),
        "tipo_vp": MultipartFile.fromString(stringTypeStipulatedValue),
        "imovel_id": MultipartFile.fromString(widget.geoData['selected_building_id']?.toString() ?? ''),
        "agente": MultipartFile.fromString(agente),
        "longitude": MultipartFile.fromString(locationLog.toString()),
        "latitude": MultipartFile.fromString(locationLat.toString()),
        "tipo": MultipartFile.fromString(''), 
        "finalidade": MultipartFile.fromString(purposeRopertyControllerTextValue),
        "contribuente": MultipartFile.fromString(nic),
        "data_construcao": MultipartFile.fromString(strDateControlerText.text),
        "area_construida": MultipartFile.fromString(areaConstruidaController.text),
        "area_terreno": MultipartFile.fromString(area_do_talhaoController.text),
        "im_bairro": MultipartFile.fromString(bairroController.text),
        "im_municipio": MultipartFile.fromString(agentMunCode),
        "numero_contador": MultipartFile.fromString(counterNumberController.text),
        "numero_andares": MultipartFile.fromString(numberFloorsControlerText.text),
        "numero_flats": MultipartFile.fromString(numberFlatsControlerText.text),
        "numero_pf": MultipartFile.fromString(supplyPointController.text),
        "unidade_id": MultipartFile.fromString(communityUnityValueCode),
        "tipo_construcao": MultipartFile.fromString(typeConstructionValueCode),
        "area_isentada": MultipartFile.fromString(""),
        "observacao": MultipartFile.fromString(""),
        "classe_imovel": MultipartFile.fromString(classImovelControllerTextValue),
        "status_isencao": MultipartFile.fromString(""),
        "location_building_list": MultipartFile.fromString(jsonEncode(loactionTestListBuilding)),
        "is_not_wasteland": MultipartFile.fromString(jsonEncode(isNotWasteland)),
        "location_test_list": MultipartFile.fromString(jsonEncode(loactionTestList)),
        "terreno_id": MultipartFile.fromString(widget.geoData['terreno_id']?.toString() ?? ''),
        'geo_data': MultipartFile.fromString(jsonEncode(widget.geoData)),
        'evaluation_data': MultipartFile.fromString(jsonEncode(widget.evaluationData)),
        'has_building_characteristics': MultipartFile.fromString(widget.hasBuildingCharacteristics.toString()),
        'bairro_zone_id': MultipartFile.fromString(groupValueZoneBairroCode),
      };

      if (widget.selectedFeatureParcel != null) {
        dataMap["selected_parcel_id"] = MultipartFile.fromString(widget.selectedFeatureParcel!.id);
        dataMap["selected_parcel_data"] = MultipartFile.fromString(jsonEncode(widget.selectedFeatureParcel!.toJson()));
      }
      if (widget.hasBuildingCharacteristics && widget.evaluationData['building_characteristics'] != null) {
        dataMap['building_characteristics'] = MultipartFile.fromString(
          jsonEncode(widget.evaluationData['building_characteristics'])
        );
      }

      if (agentMunCode == "40") {
        dataMap.addAll({
          "tem_duat": MultipartFile.fromString(nivelProcessualStatus[NivelProcessual.temDuat]! ? '1' : '0'),
          "tem_licenca_construcao": MultipartFile.fromString(nivelProcessualStatus[NivelProcessual.temLicencaConstrucao]! ? '1' : '0'),
          "tem_licenca_utilizacao": MultipartFile.fromString(nivelProcessualStatus[NivelProcessual.temLicencaUtilizacao]! ? '1' : '0'),
          "tem_titulo_propriedade": MultipartFile.fromString(nivelProcessualStatus[NivelProcessual.temTituloPropriedade]! ? '1' : '0'),
          "pagamento_ipra": MultipartFile.fromString(pagamentoIpraController.text),
          "situacao": MultipartFile.fromString(selectedSituacao ?? ''),
          "ocupacao": MultipartFile.fromString(selectedOcupacao ?? ''),
          "patrimonio": MultipartFile.fromString(selectedPatrimonio ?? ''),
          "finalidade_matola": MultipartFile.fromString(selectedFinalidadeMatola ?? ''),
          "conflitos": MultipartFile.fromString(selectedConflitos == 'Sim' ? '1' : '0'),
          "observacaoes_matola": MultipartFile.fromString(observacoesMatolaController.text),
        });

        if (imagemDocumentoMatola != null) {
          dataMap["imagem_documento"] = await MultipartFile.fromFile(
            imagemDocumentoMatola!.path,
            filename: imagemDocumentoMatola!.name,
          );
        }
      }

      FormData data = FormData.fromMap(dataMap);
    
      var resp = await GenericRequest().sendFeatureIpraSave(data);
      if (resp.statusCode == 200){
        if (resp.data is Map<String, dynamic> && resp.data.containsKey('registered_number')) {
          setState(() {
            registeredNumber = resp.data['registered_number'] ?? '';
            savedError = false;
            savedSuccess = true;
            loading = false;
          });
        } else {
          setState(() {
            registeredNumber = '';
            savedError = false;
            savedSuccess = true;
            loading = false;
          });
        }
      } else {
        setState(() {
          savedError = true;
          savedSuccess = false;
          loading = false;
        });
      }
    } catch (e) {
      print("Erro ao submeter formulário: $e");
      setState(() {
        savedError = true;
        savedSuccess = false;
        loading = false;
      });
    } finally {
      Navigator.pop(context);
      LoadingService().hide(context);
    }
  }

  bool validateFormFields() {
    // Se veio com características da API, validação é mais flexível
    if (widget.hasBuildingCharacteristics) {
      if (adminPostValueCode.isEmpty || bairroController.text.isEmpty) {
        var snackBar = CustomSnackBar().errorSnackBar('Por favor, preencha o posto administrativo e bairro');
        showSnackBar(snackBar);
        return false;
      }
      
      if (isImage) {
        return true;
      } else {
        var snackBar = CustomSnackBar().errorSnackBar('Por favor, tire a foto do terreno/casa.');
        showSnackBar(snackBar);
        return false;
      }
    }
    
    // Validação normal para dados do formulário
    if (adminPostValueCode.isEmpty || bairroController.text.isEmpty || purposeRopertyControllerTextValue.isEmpty) {
      var snackBar = CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos obrigatórios');
      showSnackBar(snackBar);
      return false;
    }

    if (isNotWasteland) {
      if (strDateControlerText.text.isEmpty) {
        var snackBar = CustomSnackBar().errorSnackBar('Por favor, preencha o ano de construção');
        showSnackBar(snackBar);
        return false;
      }
      
      var dateTime = DateTime.now();
      if (int.tryParse(strDateControlerText.text) == null || 
          int.parse(strDateControlerText.text) > dateTime.year ||
          int.parse(strDateControlerText.text) < 1970) {
        var snackBar = CustomSnackBar().errorSnackBar('Por favor, insira uma data válida');
        showSnackBar(snackBar);
        return false;
      }
      
      if (isCalculatedTypeStipulatedValue && activityValueTypeControler.text.isEmpty) {
        var snackBar = CustomSnackBar().errorSnackBar('Por favor, preencha o valor estipulado');
        showSnackBar(snackBar);
        return false;
      }
    }

    if (!isImage) {
      var snackBar = CustomSnackBar().errorSnackBar('Por favor, tire a foto do terreno/casa');
      showSnackBar(snackBar);
      return false;
    }

    return true;
  }

  getAdminPost() async {
    setState(() {
      adminPostLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? munCode = prefs.getString(PreferencesKeys.userMunicipio);
    var data = <String, dynamic>{};
    data['municipio'] = munCode;
    var resp = await GenericRequest().getAdminPost(data);
    if (munCode != null) {
      setState(() {
        agentMunCode = munCode;
        resp.data.forEach((e) => adminPostList.add(PostoModel.fromJson(e)));
      });
    }
    setState(() {
      adminPostLoading = false;
    });
  }

  getBairroZone(bairroId) async {
    setState(() {
      zoneBairroLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? munCode = prefs.getString(PreferencesKeys.userMunicipio);
    var data = <String, dynamic>{};
    data['municipio_id'] = munCode;
    data['nome_bairro'] = bairroId;
    var resp = await GenericRequest().getBairroZone(data);
    if (resp.statusCode == 200){
      setState(() {
        resp.data.forEach((e) => zoneBairro.add(ZonaBairro.fromJson(e)));
      });
    }
    
    setState(() {
      zoneBairroLoading = false;
    });
  }

  getBairros(String post_id) async {
    setState(() {
      bairroTextControl = 'Selecione o bairro';
      bairroLoading = true;
    });
    var data = <String, dynamic>{};
    data['admin_post'] = post_id;
    var resp = await GenericRequest().getBairroByAdminPost(data);

    if (resp.statusCode == 200) {
      setState(() {
        bairroModel.clear();
        resp.data.forEach((item) => bairroModel.add(BairroModel.fromJson(item)));
        bairroLoading = false;
      });
    } else {
      var snackBar = CustomSnackBar().errorSnackBar('Erro ao carregar bairros');
      showSnackBar(snackBar);
      setState(() {
        bairroLoading = false;
      });
    }
  }
  
  getProvinceAssets() {
    // Implementação existente
  }
  
  getAssets() async {
    setState(() {
      assetsLoading = true;
    });
    var resp = await GenericRequest().getFormAssets();
    var jsonResp = jsonDecode(resp);
    setState(() {
      finalidadeList.clear();
      jsonResp.forEach((item) => finalidadeList.add(FinalidadeModel.fromJson(item)));
      assetsLoading = false;
    });
  }
  
  showSnackBar(SnackBar snackBar) {
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  getCommunityUnityByBairro(nameBairro) async {
    setState(() {
      communityUnityLoading = true;
    });
    var data = <String, dynamic>{};
    data['bairro'] = nameBairro;
    data['municipio'] = agentMunCode;
    var resp = await GenericRequest().getCommunityUnity(data);
    
    setState(() {
      communityUnityList.clear();
      if(resp.data is List){
        resp.data.forEach((item) => communityUnityList.add(CommunityUnity.fromJson(item)));
      }
      communityUnityLoading = false;
    });
  }

  // Métodos vazios para compatibilidade
  trackLocation() {}
  showAlertInfo() {}
  showErrorAlert() {}
  reloadBuildingMap(markersBuilding, lstLandlocationBuilding, loactionTestListBuilding, markerIdBuilding) {}
  disableMap(loadMapData, loadMapDataBuilding) {}
  trackCurentTrackMarker(LatLng latlang, markerId, markers, lstLandlocation, loactionTestList) {}
  caluleAreaFromTerrenoPoligon() {}
  caluleAreaFromBuildingPoligon() {}
  takeSnapShot() {}
  getMunicipio(String province) {}
}