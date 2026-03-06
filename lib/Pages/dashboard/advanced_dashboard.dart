import 'dart:convert';

import 'package:chokwe_forms/Models/form_item.dart';
import 'package:chokwe_forms/Pages/Authentication/nic_validation.dart';
import 'package:chokwe_forms/Pages/CitizenValidation/nic_validation_page.dart';
import 'package:chokwe_forms/Services/constants/application.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/application.dart';
import 'package:chokwe_forms/Services/system/errors_munitor.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/AlertDialog/custom.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/button_sheet.dart';
import 'package:chokwe_forms/components/widget/custom_form_style.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/divider/custom_devider.dart';
import 'package:chokwe_forms/components/widget/progress_indicator/shimmer/basics.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

class AdvancedDashboardPage extends StatefulWidget {
  const AdvancedDashboardPage({super.key});

  @override
  State<AdvancedDashboardPage> createState() => _AdvancedDashboardPageState();
}

class _AdvancedDashboardPageState extends State<AdvancedDashboardPage>
    with TickerProviderStateMixin {
  TextEditingController memberNicController = TextEditingController();
  AnimationController? _animationController;
  ScrollController _scrollController = ScrollController();

  final _modelScaffoldKey = GlobalKey<ScaffoldMessengerState>();
  bool registerAreaControl = false;
  bool loading = false;
  bool validMatrizPredialFrom = false;
  bool ipaFrom = false;
  bool fineFrom = false;
  bool otherFrom = false;
  bool validBancaFixaFrom = false;
  bool validTaeFrom = false;
  bool useCustomForm = false;
  bool isMaxixe = false;

  String user_full_name = 'Anonymous';
  String matrizPredialFromVersion = '0.0';
  String bancaFixaFromVersion = '0.0';
  String taeFromVersion = '0.0';
  String groundFromVersion = '0.0';
  String mappedGroundFromVersion = '0.0';
  double locationLat = 0;
  double locationLog = 0;
  String ipaFormVersion = '0.0';
  String fineFormVersion = '0.0';
  String otherFromVersion = '0.0';
  String _userFullName = 'Técnico';
  bool _isLoading = true;
  ApiError? _apiError; 
  bool _isMaxixe = false; 

  List<FormItem> _formItems = [];


  @override
  initState() {
    super.initState();
    // getUserFullName();
    // getAndVerifyFormVersion();
    _animationController = BottomSheet.createAnimationController(this);
    _animationController!.duration = Duration(milliseconds: 500);
    // trackLocation();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _getUserFullName();
    await _validateFormType();
    await _getAndVerifyFormVersion();
    trackLocation(); 
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basicProfile(context, user_full_name, Ionicons.wallet, '/payments_dashboard'),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }


  Future<void> _getAndVerifyFormVersion() async {
    setState(() {
      _isLoading = true;
      _apiError = null;
    });
    
    final formData = <String, dynamic>{
      'mobile_version': ApplicationConstants.appVersion,
      'ipa_version': ApplicationConstants.ipaFormVersion,
      'fine_version': ApplicationConstants.fineFormVersion,
      'other_version': ApplicationConstants.otherFormVersion,
      'banca_fixa_version': ApplicationConstants.bancaFixaFormVersion,
      'matriz_predial_version': ApplicationConstants.matrizPredialFormVersion,
      'tae_version': ApplicationConstants.taeFormVersion,
      'ground_version': ApplicationConstants.groundFormVersion,
      'mapped_ground_version': ApplicationConstants.mappedGroundFormVersion,
    };
    
    
    try {
        var resp = await ApplicationRequests().getFormsVersion(formData);
        var jsonResp = jsonDecode(resp);
        double height = MediaQuery.of(context).size.height;
        _formItems = [
          _buildFormItem(
            title: "Matriz Predial",
            description: "Formulário para cadastro de imóveis",
            versionData: jsonResp['matriz_predial_version']!,
            icon: Ionicons.home_sharp,
            routeName: '/matriz_predial_form_2',
            isImmobileValidate: true,
            infoContent:  CustomForStyle().matrizPredial( _scrollController,height),
          ),
          // _buildFormItem(
          //   title: "IPA",
          //   description: "Formulário para Imposto Predial Autárquico",
          //   versionData: jsonResp['ipa_version']!,
          //   icon: Ionicons.documents_sharp,
          //   routeName: '/ipa_confirmation_page',
          //   isLandForm: true,
          // ),
         
          // _buildFormItem(
          //   title: "Bancas Fixas",
          //   description: "Formulário para cadastro de bancas fixas",
          //   versionData: jsonResp['banca_fixa_version']!,
          //   icon: Ionicons.storefront_sharp,
          //   routeName: _isMaxixe ? '/custom_bancas_fixas_form' : '/bancas_fixas_form',
          //   isFixedStoreValidate: !_isMaxixe,
          // ),
          
          // _buildFormItem(
          //   title: "TAE",
          //   description: "Formulário para cadastro de Atividade Económica",
          //   versionData: jsonResp['tae_version']!,
          //   icon: Ionicons.business_sharp,
          //   routeName: _isMaxixe ? '/tae_maxixe_form' : '/tae_form',
          //   directRedirection: true,
          // ),
          
          // _buildFormItem(
          //   title: "Transportes Públicos",
          //   description: "Formulário para cadastro de Viaturas",
          //   versionData: jsonResp['ground_version']!,
          //   icon: Ionicons.car_sharp,
          //   routeName: '/car_registration',
          //   directRedirection: true,
          // ),

          // _buildFormItem(
          //   title: "Vistoria de Terreno",
          //   description: "Formulário para cadastro do Terreno",
          //   versionData: jsonResp['mapped_ground_version']!,
          //   icon: Ionicons.map_sharp,
          //   routeName: '/land_solicitations_maputo',
          //   isLandForm: true,
          //   directRedirection: true,
          // ),
          // _buildFormItem(
          //   title: "Multas",
          //   description: "Formulário para cadastro de Multas",
          //   versionData: jsonResp['fine_version']!,
          //   icon: Ionicons.clipboard_sharp,
          //   routeName: '/fines_form',
          //   directRedirection: true,
          // ),
          // _buildFormItem(
          //   title: "Outros",
          //   description: "Outros Formulários de cadastro",
          //   versionData: jsonResp['other_version']!,
          //   icon: Ionicons.list_sharp,
          //   routeName: '/other_tax_form_validation',
          //   directRedirection: true,
          // ),
        ];

        final prefs = await SharedPreferences.getInstance();
        var matrizPredialV = double.parse(jsonResp['matriz_predial_version']['version']);
        var bancaFixa = double.parse(jsonResp['banca_fixa_version']['version']);
        var tae = double.parse(jsonResp['tae_version']['version']);
        var ground = double.parse(jsonResp['ground_version']['version']);
        prefs.setInt(PreferencesKeys.matrizPredialFormVersionKey, matrizPredialV.toInt());
        prefs.setInt(PreferencesKeys.bancaFixaFormVersionKey, bancaFixa.toInt());
        prefs.setInt(PreferencesKeys.taeFormVersionKey, tae.toInt());
        prefs.setInt(PreferencesKeys.groundFormVersionKey, ground.toInt());

    } on ApiError catch (e) {
      setState(() {
        _apiError = e;
      });
      _showErrorSnackbar(e.message);

    } catch (e) {
     
      setState(() {
        _apiError = ApiError(type: ApiFailureType.unknown, message: 'Falha desconhecida ao processar versões: ${e.toString()}');
      });
      _showErrorSnackbar('Erro interno ao processar dados.');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  

  
  Future<void> _getUserFullName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      user_full_name = prefs.getString(PreferencesKeys.stmUserName) ?? 'Técnico Anónimo';
    });
  }

  Future<void> _validateFormType() async {
    final prefs = await SharedPreferences.getInstance();
    final agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    if (agentMunicipio == '44') {
      setState(() {
        _isMaxixe = true;
      });
    }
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
        });
      } else {
        showAlertInfo();
      }
      // Position position =  await LocationServices().determinePosition();
      // print("Get position $position");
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

  redirectToOutdatePage() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/outdate_page', (route) => false);
  }

  validateFormType() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);

    if (agentMunicipio == '44') {
      setState(() {
        useCustomForm = true;
        isMaxixe = true;
      });
    }
  }

  FormItem _buildFormItem({
    required String title,
    required String description,
    required Map<String, dynamic> versionData,
    required IconData icon,
    required String routeName,
    Widget? infoContent,
    bool isLandForm = false,
    bool isImmobileValidate = false,
    bool isFixedStoreValidate = false,
    bool directRedirection = false,
  }) {
    return FormItem(
      title: title,
      description: description,
      version: versionData['version'] as String,
      isValid: versionData['valid'] as bool,
      routeName: routeName,
      icon: icon,
      isLandForm: isLandForm,
      isImmobileValidate: isImmobileValidate,
      isFixedStoreValidate: isFixedStoreValidate,
      directRedirection: directRedirection,
      infoContent: infoContent,
    );

    
  }

  void _redirectToOutdatePage() {
    Navigator.of(context).pushNamedAndRemoveUntil('/outdate_page', (route) => false);
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _navigateToValidationPage(BuildContext context, FormItem item) {
    if (!item.isValid) {
      _redirectToOutdatePage();
      return;
    }

    // if (item.infoContent != null) {
    //    _showInfoBottomSheet(context, item.infoContent!);
    //    return;
    // }

    // if (item.directRedirection) {
    //     // Direcionamento direto
    //     Navigator.of(context).pushNamed(item.routeName);
    //     return;
    // }

    showModalBottomSheet<dynamic>(
        useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.5),
        isScrollControlled: true,
        context: context,
        transitionAnimationController: _animationController,
        builder: (BuildContext bc) {
          return NicValidationPageExtended(
              isLandForm: item.isLandForm,
              directRedirection: item.directRedirection,
              isImmobileValidate: item.isImmobileValidate,
              isFixedStoreValidate: item.isFixedStoreValidate,
              builderContext: bc,
              routeName: item.routeName);
        });
  }

  void _showInfoBottomSheet(BuildContext context, Widget content) {
    showModalBottomSheet<dynamic>(
        useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.5),
        isScrollControlled: true,
        context: context,
        transitionAnimationController: _animationController,
        builder: (BuildContext bc) {
          return ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.of(
                                context)
                            .size
                            .height *
                        5),
            child: ButtonSheetInfo(
              description: content,
            ),
          );
        });
  }


  Widget _buildBody() {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          padding: EdgeInsets.all(7),
          itemCount: 6,
          itemBuilder: (_, __) => ShimmerLoading().formCardInfo(
            MediaQuery.of(context).size.height, 
            MediaQuery.of(context).size.width,
          ),
        ),
      );
    }
    
    if (_apiError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _buildErrorWidget(_apiError!),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // const Padding(
          //   padding: EdgeInsets.only(bottom: 16.0),
          //   child: Text(
          //     "Selecione um formulário de cadastro:",
          //     style: TextStyle(
          //       fontSize: 18, 
          //       fontWeight: FontWeight.bold, 
          //       color: Colors.black87
          //     ),
          //   ),
          // ),
          
          Expanded(
            child: ListView.builder(
              itemCount: _formItems.length,
              itemBuilder: (context, index) {
                return _buildFormCard(_formItems[index]);
              },
            ),
          ),
        ],
      ),
    );
  }


   Widget _buildErrorWidget(ApiError error) {
    IconData icon;
    Color color;
    String title;

    switch (error.type) {
      case ApiFailureType.noInternet:
        icon = Ionicons.cloud_offline_outline;
        color = Colors.orange.shade700;
        title = 'Sem Internet';
        break;
      case ApiFailureType.communicationFailure:
        icon = Ionicons.timer_outline;
        color = Colors.deepOrange;
        title = 'Tempo Limite';
        break;
      case ApiFailureType.internalServerError:
        icon = Ionicons.server_outline;
        color = Colors.red.shade700;
        title = 'Erro do Servidor';
        break;
      case ApiFailureType.clientError:
        icon = Ionicons.alert_circle_outline;
        color = Colors.red;
        title = 'Erro no Pedido';
        break;
      default:
        icon = Ionicons.help_circle_outline;
        color = Colors.grey;
        title = 'Erro Desconhecido';
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 60, color: color),
            const SizedBox(height: 15),
            Text(
              title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _getAndVerifyFormVersion,
              icon: const Icon(Ionicons.refresh_outline),
              label: const Text("Tentar Novamente"),
              style: ElevatedButton.styleFrom(
                backgroundColor: DefaultAppTheme.baseColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(FormItem item) {
    final bool isAvailable = item.isValid;
    final Color cardColor = isAvailable ? Colors.white : Colors.grey.shade100;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isAvailable ? DefaultAppTheme.baseColor.withOpacity(0.5) : Colors.red.shade200,
          width: 1,
        ),
      ),
      color: cardColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navigateToValidationPage(context, item),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isAvailable ? DefaultAppTheme.baseColor : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 15),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: DefaultAppTheme().formTitleTextStyle().copyWith(
                        color: isAvailable ? Colors.black87 : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAvailable ? item.description : 'VERSÃO DESATUALIZADA. Por favor, atualize.',
                      style: DefaultAppTheme().descriptionTextStyle().copyWith(
                        color: isAvailable ? Colors.black54 : Colors.red.shade400,
                        fontStyle: isAvailable ? FontStyle.normal : FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: DefaultAppTheme.baseColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "v${item.version}",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: DefaultAppTheme.baseColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),

                  if (item.infoContent != null)
                    InkWell(
                      onTap: () => _showInfoBottomSheet(context, item.infoContent!),
                      child: const Padding(
                        padding: EdgeInsets.only(top: 4.0),
                        child: Icon(Ionicons.information_circle_outline, size: 20, color: Colors.black54),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
