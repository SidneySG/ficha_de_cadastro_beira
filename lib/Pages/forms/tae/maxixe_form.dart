import 'dart:convert';

import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/tae_activity.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/Services/system/uuid.dart';
import 'package:chokwe_forms/components/AlertDialog/custom.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/dropDown/expanded_section.dart';
import 'package:chokwe_forms/components/widget/dropDown/scroll_bar.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:chokwe_forms/components/widget/success_page.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MaxixeTaeFormPage extends StatefulWidget {
  const MaxixeTaeFormPage({super.key});

  @override
  State<MaxixeTaeFormPage> createState() => _MaxixeTaeFormPageState();
}

class _MaxixeTaeFormPageState extends State<MaxixeTaeFormPage> {
  TextEditingController bairroController = TextEditingController();
  TextEditingController taeActivityController = TextEditingController();
  TextEditingController occupiedAreaController = TextEditingController();
  String bairroTextControl = 'Selecione o bairro';
  String taeActivityTextControl = 'Selecione o actividade';

  bool savedError = false;
  bool savedSuccess = false;
  bool confimationPage = false;
  bool bairroLoading = false;
  bool loading = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool activityLoading = false;

  List<BairroModel> bairroModel = [];
  List<TaeActivityModel> taeActivityList = [];

  int? selectedValControl;
  int? selectedValControl1;
  String baseAmount = "0";
  double locationLat = 0;
  double locationLog = 0;

  final formatCurrency = NumberFormat.currency(symbol: "");
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getBairros();
    getTaeActivity();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.taeFormDescription),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(top: 35, left: 10, right: 10),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(7),
                height: height * 0.70,
                width: width * 1,
                decoration: DefaultAppTheme().formContainerStyle(),
                child: SingleChildScrollView(
                  child: savedError
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: height * 0.15,
                            ),
                            Image.asset(
                              'lib/components/assets/icons/erroricon.png',
                              height: 200,
                            ),
                            Text(
                              "Não foi possível submeter os seus dados, tente novamente.",
                              style: DefaultAppTheme()
                                  .descriptionSizedTextStyle(15.0),
                              textAlign: TextAlign.center,
                            )
                          ],
                        )
                      : savedSuccess
                          ? ConfirmationPageServices().success(
                              height, "Formulário submetido com sucesso")
                          : confimationPage
                              ? AnimatedOpacity(
                                  opacity: confimationPage ? 1.0 : 0.0,
                                  duration: const Duration(seconds: 1),
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: 10, right: 10, top: 10),
                                    child: Column(
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text("Confirme os dados",
                                                style: DefaultAppTheme()
                                                    .formInputTextSizedStyle(
                                                        18.0)),
                                            SizedBox(
                                              width: width * 0.03,
                                            ),
                                            InkWell(
                                              onTap: () {
                                                loading
                                                    ? const SizedBox()
                                                    : setState(() {
                                                        confimationPage = false;
                                                      });
                                              },
                                              child: Image.asset(
                                                IconApp.editIcon,
                                                height: 20,
                                              ),
                                            )
                                          ],
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Bairro:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(bairroTextControl,
                                                style: DefaultAppTheme()
                                                    .titleTextStyle()),
                                          ],
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Actividade:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Flexible(
                                              child: Text(
                                                taeActivityTextControl,
                                                style: DefaultAppTheme()
                                                    .titleTextStyle(),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 1,
                                                softWrap: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Área ocupada:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(occupiedAreaController.text,
                                                style: DefaultAppTheme()
                                                    .titleTextStyle()),
                                          ],
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Valor base:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                              '${formatCurrency.format(double.parse(baseAmount))} MT',
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    SizedBox(height: height * 0.01),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        CustomInput().defaultFormInputLabal(
                                            bairroLoading
                                                ? 'Carregando bairos'
                                                : 'Bairro'),
                                        SizedBox(height: height * 0.003),
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: DefaultAppTheme.bgInputColor,
                                          ),
                                          child: Column(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    isStrechedDropDown1 =
                                                        !isStrechedDropDown1;
                                                  });
                                                },
                                                child: Container(
                                                    height: height * 0.060,
                                                    width: double.infinity,
                                                    padding: EdgeInsets.only(
                                                        right: 10),
                                                    // constraints: BoxConstraints(
                                                    //     // minHeight: 45,
                                                    //     // minWidth: double.infinity,
                                                    //     ),
                                                    // alignment: Alignment.center,
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        20,
                                                                    vertical:
                                                                        10),
                                                            child: Text(
                                                              bairroTextControl,
                                                            ),
                                                          ),
                                                        ),
                                                        GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown1 =
                                                                    !isStrechedDropDown1;
                                                              });
                                                            },
                                                            child: Image.asset(
                                                              isStrechedDropDown1
                                                                  ? IconApp
                                                                      .arrowUpCircle
                                                                  : IconApp
                                                                      .arrowDownCircle,
                                                              height: 20,
                                                            )),
                                                      ],
                                                    )),
                                              ),
                                              ExpandedSection(
                                                expand: isStrechedDropDown1,
                                                height: 100,
                                                child: MyScrollbar(
                                                  builder: (context,
                                                          scrollController2) =>
                                                      ListView.builder(
                                                          padding:
                                                              EdgeInsets.all(0),
                                                          controller:
                                                              scrollController2,
                                                          shrinkWrap: true,
                                                          itemCount: bairroModel
                                                              .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(bairroModel[
                                                                        index]
                                                                    .nomeBairro
                                                                    .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    selectedValControl,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    selectedValControl =
                                                                        val!;
                                                                    bairroTextControl = bairroModel[
                                                                            index]
                                                                        .nomeBairro
                                                                        .toString();
                                                                    bairroController
                                                                        .text = bairroModel[
                                                                            index]
                                                                        .bairroId
                                                                        .toString();
                                                                  });
                                                                });
                                                          }),
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: height * 0.01),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        CustomInput().defaultFormInputLabal(
                                            activityLoading
                                                ? 'Carregando Actividades'
                                                : 'Actividade'),
                                        SizedBox(height: height * 0.003),
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: DefaultAppTheme.bgInputColor,
                                          ),
                                          child: Column(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    isStrechedDropDown1 = false;
                                                    isStrechedDropDown2 =
                                                        !isStrechedDropDown2;
                                                  });
                                                },
                                                child: Container(
                                                    height: height * 0.060,
                                                    width: double.infinity,
                                                    padding: EdgeInsets.only(
                                                        right: 10),
                                                    // constraints: BoxConstraints(
                                                    //     // minHeight: 45,
                                                    //     // minWidth: double.infinity,
                                                    //     ),
                                                    // alignment: Alignment.center,
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        20,
                                                                    vertical:
                                                                        10),
                                                            child: Text(
                                                              taeActivityTextControl,
                                                            ),
                                                          ),
                                                        ),
                                                        GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown1 =
                                                                    false;
                                                                isStrechedDropDown2 =
                                                                    !isStrechedDropDown2;
                                                              });
                                                            },
                                                            child: Image.asset(
                                                              isStrechedDropDown2
                                                                  ? IconApp
                                                                      .arrowUpCircle
                                                                  : IconApp
                                                                      .arrowDownCircle,
                                                              height: 20,
                                                            )),
                                                      ],
                                                    )),
                                              ),
                                              ExpandedSection(
                                                expand: isStrechedDropDown2,
                                                height: 100,
                                                child: MyScrollbar(
                                                  builder: (context,
                                                          scrollController2) =>
                                                      ListView.builder(
                                                          padding:
                                                              EdgeInsets.all(0),
                                                          controller:
                                                              scrollController2,
                                                          shrinkWrap: true,
                                                          itemCount:
                                                              taeActivityList
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(
                                                                    taeActivityList[
                                                                            index]
                                                                        .nome
                                                                        .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    selectedValControl1,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    selectedValControl1 =
                                                                        val!;
                                                                    taeActivityTextControl =
                                                                        taeActivityList[index]
                                                                            .nome
                                                                            .toString();
                                                                    taeActivityController
                                                                        .text = taeActivityList[
                                                                            index]
                                                                        .id
                                                                        .toString();
                                                                    baseAmount = taeActivityList[
                                                                            index]
                                                                        .valorBase
                                                                        .toString();
                                                                  });
                                                                });
                                                          }),
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: height * 0.01),
                                    CustomInput()
                                        .defaultFormInputLabal('Área ocupada'),
                                    SizedBox(height: height * 0.003),
                                    CustomInput().defaultFormInput(
                                        height,
                                        width,
                                        occupiedAreaController,
                                        'number',
                                        255),
                                  ],
                                ),
                ),
              ),
              SizedBox(height: height * 0.02),
              savedSuccess
                  ? SizedBox.shrink()
                  : SizedBox(
                      width: width * 1,
                      child: ElevatedButton.icon(
                        icon: const SizedBox.shrink(),
                        style: DefaultAppTheme().buttonFormStyle(),
                        label: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                          child: loading
                              ? LoadingIndicator.simpleLoading()
                              : Text(
                                  savedError
                                      ? "Voltar"
                                      : confimationPage
                                          ? "Confirmo"
                                          : "Submeter",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 15),
                                ),
                        ),
                        onPressed: () {
                          validadeFormFields()
                              ? loading
                                  ? SizedBox.shrink()
                                  : savedError
                                      ? setState(() {
                                          confimationPage = false;
                                          savedError = false;
                                          savedSuccess = false;
                                        })
                                      : confimationPage
                                          ? sendFormData()
                                          : setState(() {
                                              confimationPage = true;
                                            })
                              : const SizedBox();
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  sendFormData() async {
    setState(() {
      loading = true;
    });
    await trackLocation();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    var formVersion = prefs.getInt(PreferencesKeys.bancaFixaFormVersionKey);
    var nic = prefs.getString(PreferencesKeys.userNic);
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);

    var agente = prefs.getString(PreferencesKeys.stmUserId);
    var formData = <String, dynamic>{};
    formData['nic'] = nic;
    formData['municipio_id'] = agentMunicipio;
    formData['agente'] = agente;
    formData['bairro'] = bairroController.text;
    formData['area_ocupada'] = occupiedAreaController.text;
    formData['activity_id'] = taeActivityController.text;
    formData['latitude'] = locationLat;
    formData['longitude'] = locationLog;
    formData['form_id'] = UUIDService().formID(formVersion!);
    var resp = await GenericRequest().saveMaxixeTae(formData);
    if (resp == 200) {
      setState(() {
        savedError = false;
        savedSuccess = true;
        loading = false;
      });
    } else {
      setState(() {
        savedError = true;
        savedSuccess = false;
        loading = false;
      });
    }
  }

  getBairros() async {
    setState(() {
      bairroTextControl = 'Selecione o bairro';
      bairroLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    var data = <String, dynamic>{};
    data['municipio'] = agentMunicipio;
    var resp = await GenericRequest().getBairro(data);
    var jsonData = jsonDecode(resp);

    if (jsonData.containsKey('data')) {
      print("Show result bairos ${jsonData['data'][1]}");
      setState(() {
        jsonData['data']
            .forEach((item) => bairroModel.add(BairroModel.fromJson(item)));
        bairroLoading = false;
      });
    } else {
      // var snackBar = CustomSnackBar().errorSnackBar(jsonData['message']);
      // showSnackBar(snackBar);
      print("Show Error message ${jsonData['message']}");
    }
  }

  getTaeActivity() async {
    setState(() {
      activityLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    var data = <String, dynamic>{};
    // data['municipio_id'] = agentMunicipio;
    data['municipio_id'] = '44';
    var resp = await GenericRequest().getTaeActivityList(data);
    var jsonData = jsonDecode(resp);

    if (jsonData.containsKey('data')) {
      setState(() {
        jsonData['data'].forEach(
            (item) => taeActivityList.add(TaeActivityModel.fromJson(item)));
        activityLoading = false;
      });
    }
  }

  bool validadeFormFields() {
    if (bairroController.text.isEmpty ||
        taeActivityController.text.isEmpty ||
        occupiedAreaController.text.isEmpty) {
      var snackBar =
          CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos');
      showSnackBar(snackBar);
      return false;
    } else {
      return true;
    }
  }

  showSnackBar(snackBar) {
    // widget.snakBarKey.currentState!.showSnackBar(snackBar);
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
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
}
