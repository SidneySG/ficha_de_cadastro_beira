import 'dart:convert';

import 'package:chokwe_forms/Pages/Authentication/nic_validation.dart';
import 'package:chokwe_forms/Services/constants/application.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/application.dart';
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

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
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

  @override
  initState() {
    super.initState();
    getUserFullName();
    getAndVerifyFormVersion();
    _animationController = BottomSheet.createAnimationController(this);
    _animationController!.duration = Duration(milliseconds: 500);
    trackLocation();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basicProfile(
          context, user_full_name, Ionicons.wallet, '/payments_dashboard'),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: loading
            ? Column(
                children: [
                  ShimmerLoading().formCardInfo(height, width),
                  SizedBox(height: height * 0.02),
                  ShimmerLoading().formCardInfo(height, width),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form_2');
                              if (!validMatrizPredialFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          isLandForm: false,
                                          directRedirection: false,
                                          isImmobileValidate: true,
                                          isFixedStoreValidate: false,
                                          builderContext: bc,
                                          routeName: '/matriz_predial_form_2');
                                    });
                              }

                              // Navigator.of(context).pushNamed('/immobile_list_page');
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Row(
                                    // crossAxisAlignment:
                                    //     CrossAxisAlignment.center,
                                    // mainAxisAlignment:
                                    //     MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  "Matriz Predial",
                                                  style: DefaultAppTheme()
                                                      .formTitleTextStyle(),
                                                ),
                                                SizedBox(
                                                  width: width * 0.01,
                                                ),
                                                Text(
                                                  "v$matrizPredialFromVersion",
                                                  style: DefaultAppTheme()
                                                      .descriptionSizedTextStyle(
                                                          9.0),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              "Formulário para cadastro de imóveis",
                                              style: DefaultAppTheme()
                                                  .descriptionTextStyle(),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // SizedBox(
                                      //   width: width * 0.35,
                                      // ),
                                      // Expanded(child: Text("")),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        // padding: EdgeInsets.only(top: 6),
                                        child: InkWell(
                                          onTap: () {
                                            showModalBottomSheet<dynamic>(
                                                useRootNavigator: true,
                                                barrierColor: Colors.black
                                                    .withOpacity(0.5),
                                                isScrollControlled: true,
                                                context: context,
                                                transitionAnimationController:
                                                    _animationController,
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
                                                      description: CustomForStyle()
                                                          .matrizPredial(
                                                              _scrollController,
                                                              height),
                                                    ),
                                                  );
                                                });
                                          },
                                          child: Container(
                                            padding: EdgeInsets.all(3),
                                            height: height * 0.04,
                                            width: width * 0.08,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                color: DefaultAppTheme
                                                    .bgColorPages),
                                            child: Image.asset(
                                              'lib/components/assets/icons/morale_icon.png',
                                              height: 25,
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form_2');
                              if (!ipaFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          isLandForm: true,
                                          directRedirection: false,
                                          isImmobileValidate: false,
                                          isFixedStoreValidate: false,
                                          builderContext: bc,
                                          routeName: '/ipa_confirmation_page');
                                    });
                              }

                              // Navigator.of(context).pushNamed('/immobile_list_page');
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Row(
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                "IPA",
                                                style: DefaultAppTheme()
                                                    .formTitleTextStyle(),
                                              ),
                                              SizedBox(
                                                width: width * 0.01,
                                              ),
                                              Text(
                                                "v$ipaFormVersion",
                                                style: DefaultAppTheme()
                                                    .descriptionSizedTextStyle(
                                                        9.0),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            "Formulário para IPA",
                                            style: DefaultAppTheme()
                                                .descriptionTextStyle(),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form');

                              if (!validBancaFixaFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          isLandForm: false,
                                          directRedirection: false,
                                          isImmobileValidate: false,
                                          // isFixedStoreValidate: true,
                                          isFixedStoreValidate: !useCustomForm,
                                          builderContext: bc,
                                          // routeName: '/bancas_fixas_form'
                                          routeName: useCustomForm
                                              ? '/custom_bancas_fixas_form'
                                              : '/bancas_fixas_form');
                                    });
                              }
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Bancas Fixas",
                                            style: DefaultAppTheme()
                                                .formTitleTextStyle(),
                                          ),
                                          SizedBox(
                                            width: width * 0.01,
                                          ),
                                          Text(
                                            "v$bancaFixaFromVersion",
                                            style: DefaultAppTheme()
                                                .descriptionSizedTextStyle(9.0),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Formulário para cadastro de bancas fixas",
                                        style: DefaultAppTheme()
                                            .descriptionTextStyle(),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form');
                              if (!validTaeFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          isLandForm: false,
                                          directRedirection: true,
                                          isImmobileValidate: false,
                                          isFixedStoreValidate: false,
                                          builderContext: bc,
                                          routeName: isMaxixe
                                              ? '/tae_maxixe_form'
                                              : '/tae_form');
                                    });
                              }
                            },
                            child: Row(
                              // crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "TAE",
                                            style: DefaultAppTheme()
                                                .formTitleTextStyle(),
                                          ),
                                          SizedBox(
                                            width: width * 0.01,
                                          ),
                                          Text(
                                            'v$taeFromVersion',
                                            style: DefaultAppTheme()
                                                .descriptionSizedTextStyle(9.0),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Formulário para cadastro de Actividade Economica",
                                        style: DefaultAppTheme()
                                            .descriptionTextStyle(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(height: height * 0.02),
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form');
                              if (!validTaeFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          isLandForm: false,
                                          directRedirection: true,
                                          isImmobileValidate: false,
                                          isFixedStoreValidate: false,
                                          builderContext: bc,
                                          routeName: '/car_registration');
                                    });
                              }
                            },
                            child: Row(
                              // crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Transportes Públicos",
                                            style: DefaultAppTheme()
                                                .formTitleTextStyle(),
                                          ),
                                          SizedBox(
                                            width: width * 0.01,
                                          ),
                                          Text(
                                            'v$groundFromVersion',
                                            style: DefaultAppTheme()
                                                .descriptionSizedTextStyle(9.0),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Formulário para cadastro de Viaturas",
                                        style: DefaultAppTheme()
                                            .descriptionTextStyle(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                   
                    SizedBox(height: height * 0.02),
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form');
                              if (!validTaeFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          directRedirection: true,
                                          isImmobileValidate: false,
                                          isFixedStoreValidate: false,
                                          isLandForm: true,
                                          builderContext: bc,
                                          routeName:
                                              '/land_solicitations_maputo');
                                    });
                              }
                            },
                            child: Row(
                              // crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Vistoria de Terreno",
                                            style: DefaultAppTheme()
                                                .formTitleTextStyle(),
                                          ),
                                          SizedBox(
                                            width: width * 0.01,
                                          ),
                                          Text(
                                            'v$mappedGroundFromVersion',
                                            style: DefaultAppTheme()
                                                .descriptionSizedTextStyle(9.0),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Formulário para cadastro do Terreno",
                                        style: DefaultAppTheme()
                                            .descriptionTextStyle(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form');
                              if (!fineFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          directRedirection: true,
                                          isImmobileValidate: false,
                                          isFixedStoreValidate: false,
                                          isLandForm: true,
                                          builderContext: bc,
                                          routeName: '/fines_form');
                                    });
                              }
                            },
                            child: Row(
                              // crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Multas",
                                            style: DefaultAppTheme()
                                                .formTitleTextStyle(),
                                          ),
                                          SizedBox(
                                            width: width * 0.01,
                                          ),
                                          Text(
                                            'v$fineFormVersion',
                                            style: DefaultAppTheme()
                                                .descriptionSizedTextStyle(9.0),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Formulário para cadastro de Multas",
                                        style: DefaultAppTheme()
                                            .descriptionTextStyle(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: height * 0.02),
                    Container(
                      height: height * 0.05,
                      // width: width * 0.02,
                      decoration:
                          DefaultAppTheme().bgDescriptionContainerStyle(),
                      child: Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                            onTap: () {
                              // Navigator.of(context).pushNamed('/matriz_predial_form');
                              if (!otherFrom) {
                                redirectToOutdatePage();
                              } else {
                                showModalBottomSheet<dynamic>(
                                    useRootNavigator: true,
                                    barrierColor: Colors.black.withOpacity(0.5),
                                    isScrollControlled: true,
                                    context: context,
                                    transitionAnimationController:
                                        _animationController,
                                    builder: (BuildContext bc) {
                                      return NicValidationPage(
                                          directRedirection: true,
                                          isImmobileValidate: false,
                                          isFixedStoreValidate: false,
                                          isLandForm: true,
                                          builderContext: bc,
                                          routeName:
                                              '/other_tax_form_validation');
                                    });
                              }
                            },
                            child: Row(
                              // crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: height * 0.049,
                                  width: width * 0.02,
                                  decoration: DefaultAppTheme()
                                      .descriptionContainerStyle(),
                                  // child: Text("Teste description"),
                                ),
                                Container(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Outros",
                                            style: DefaultAppTheme()
                                                .formTitleTextStyle(),
                                          ),
                                          SizedBox(
                                            width: width * 0.01,
                                          ),
                                          Text(
                                            'v$otherFromVersion',
                                            style: DefaultAppTheme()
                                                .descriptionSizedTextStyle(9.0),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "Outros Formulários de cadastro",
                                        style: DefaultAppTheme()
                                            .descriptionTextStyle(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  getUserFullName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      user_full_name = prefs.getString(PreferencesKeys.stmUserName)!;
    });
   
  }

  getAndVerifyFormVersion() async {
    setState(() {
      loading = true;
    });
    validateFormType();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var formData = <String, dynamic>{};
    formData['mobile_version'] = ApplicationConstants.appVersion;
    formData['ipa_version'] = ApplicationConstants.ipaFormVersion;
    formData['fine_version'] = ApplicationConstants.fineFormVersion;
    formData['other_version'] = ApplicationConstants.otherFormVersion;
    formData['banca_fixa_version'] = ApplicationConstants.bancaFixaFormVersion;
    formData['matriz_predial_version'] =
        ApplicationConstants.matrizPredialFormVersion;
    formData['tae_version'] = ApplicationConstants.taeFormVersion;
    formData['ground_version'] = ApplicationConstants.groundFormVersion;
    formData['mapped_ground_version'] =
        ApplicationConstants.mappedGroundFormVersion;
    var resp = await ApplicationRequests().getFormsVersion(formData);
    var jsonResp = jsonDecode(resp);

    if (jsonResp.containsKey('valid')) {
      setState(() {
        loading = false;
      });
      redirectToOutdatePage();
    } else {
      setState(() {
        validMatrizPredialFrom = jsonResp['matriz_predial_version']['valid'];
        ipaFrom = jsonResp['ipa_version']['valid'];
        fineFrom = jsonResp['fine_version']['valid'];
        otherFrom = jsonResp['other_version']['valid'];
        validBancaFixaFrom = jsonResp['banca_fixa_version']['valid'];
        validTaeFrom = jsonResp['tae_version']['valid'];
        matrizPredialFromVersion =
            jsonResp['matriz_predial_version']['version'];
        bancaFixaFromVersion = jsonResp['banca_fixa_version']['version'];
        taeFromVersion = jsonResp['tae_version']['version'];
        groundFromVersion = jsonResp['ground_version']['version'];
        mappedGroundFromVersion = jsonResp['mapped_ground_version']['version'];
        ipaFormVersion = jsonResp['ipa_version']['version'];
        fineFormVersion = jsonResp['fine_version']['version'];
        otherFromVersion = jsonResp['other_version']['version'];
        loading = false;
      });

      var matrizPredialV =
          double.parse(jsonResp['matriz_predial_version']['version']);
      var bancaFixa = double.parse(jsonResp['banca_fixa_version']['version']);
      var tae = double.parse(jsonResp['tae_version']['version']);
      var ground = double.parse(jsonResp['ground_version']['version']);
      prefs.setInt(
          PreferencesKeys.matrizPredialFormVersionKey, matrizPredialV.toInt());
      prefs.setInt(PreferencesKeys.bancaFixaFormVersionKey, bancaFixa.toInt());
      prefs.setInt(PreferencesKeys.taeFormVersionKey, tae.toInt());
      prefs.setInt(PreferencesKeys.groundFormVersionKey, ground.toInt());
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
}
