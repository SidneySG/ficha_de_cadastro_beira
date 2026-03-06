import 'dart:convert';

import 'package:chokwe_forms/Models/activity_type.dart';
import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/company_type.dart';
import 'package:chokwe_forms/Models/company_type.dart';
import 'package:chokwe_forms/Models/equivalent_to.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/system/uuid.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

class TAEFormPage extends StatefulWidget {
  const TAEFormPage({super.key});

  @override
  State<TAEFormPage> createState() => _TAEFormPageState();
}

List<String> _list = ["Gaza", 'Inhambane', 'Manica'];
List<String> _zoneList = [
  "Microempresa",
  'Pequena empresa',
  'Media empresa',
  'Grande empresa'
];
List<String> _companyTypeList = [
  "Microempresa",
  'Pequena empresa',
  'Media empresa',
  'Grande empresa'
];
List<String> _activityTypeList = ["Tipo 01", 'Tipo 02', 'Tipo 03'];
const List<Widget> getValueType = <Widget>[
  Text('Calculado'),
  Text('Estipulado'),
];

class _TAEFormPageState extends State<TAEFormPage> {
  TextEditingController bairroController = TextEditingController();
  TextEditingController equivalenteTextController = TextEditingController();
  TextEditingController areaOcupadaTextController = TextEditingController();
  TextEditingController activityValueTypeControler = TextEditingController();

  List<CompanyTypeModel> companyTypeList = [];
  final List<bool> _selectedTypeStipulatedValue = <bool>[true, false];
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown3 = false;
  bool isStrechedDropDown4 = false;
  bool isStrechedDropDown = false;
  bool isStrechedDropDown5 = false;
  bool isStrechedDropDown6 = false;
  bool vertical = false;
  bool savedSuccess = false;
  List<ProvinceModel> provinceList = [];

  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String zoneEquivalentTextControl = 'Selecione a zona';
  String bairroTextControl = 'Selecione o bairro';
  String activityTypeTextControl = 'Selecione';
  String activityTypeTextID = '';
  String companyTypeTextControl = 'Selecione';
  String companyTypeTextID = '';
  String groupValueMunCode = '';
  String groupValueProvinceCode = '';
  String stringTypeStipulatedValue = 'Calculado';
  String stringTypeStipulatedID = '0';
  String equivalentTextID = '';

  int? groupValue;
  int? groupValue1;
  int? groupValue2;
  int? groupValue3;
  int? groupValue4;
  int? groupValue5;
  int? groupValue6;

  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  List<MunicipioModel> municipioModel = [];
  List<BairroModel> bairroModel = [];
  List<ActivityTypeModel> activityTypeList = [];
  List<EquivalentToModel> equivalentTo = [];

  bool bairroLoading = false;
  bool muniLoading = false;
  bool provinceLoading = false;
  bool loading = false;
  bool confimationPage = false;
  bool isCalculatedTypeStipulatedValue = false;
  bool savedError = false;

  @override
  void initState() {
    // TODO: implement initState
    getProvinceAssets();
    super.initState();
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
                                                        animatedHeight = 0;
                                                        animatedHeightForm =
                                                            0.8;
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
                                              "Província:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(provinciTextControl,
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
                                              "Município:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                              municipioTypeControllerText,
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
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
                                              "Equivalente a:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                              zoneEquivalentTextControl,
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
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
                                            Text(
                                              areaOcupadaTextController.text,
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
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
                                              "Tipo de empresa",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                              companyTypeTextControl,
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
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
                                              "Tipo de actividade",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            SizedBox(
                                              width: 200,
                                              child: Text(
                                                activityTypeTextControl,
                                                style: DefaultAppTheme()
                                                    .titleTextStyle(),
                                                textAlign: TextAlign.right,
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
                                              "Tipo de valor de actividade",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                              stringTypeStipulatedValue,
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        isCalculatedTypeStipulatedValue
                                            ? Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Valor da actividade",
                                                    style: DefaultAppTheme()
                                                        .titleTextStyle(),
                                                  ),
                                                  Text(
                                                    activityValueTypeControler
                                                        .text,
                                                    style: DefaultAppTheme()
                                                        .titleTextStyle(),
                                                  ),
                                                ],
                                              )
                                            : const SizedBox.shrink(),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        CustomInput().defaultFormInputLabal(
                                            provinceLoading
                                                ? 'Carregando província'
                                                : 'Província'),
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
                                                    isStrechedDropDown2 = false;
                                                    isStrechedDropDown3 = false;
                                                    isStrechedDropDown4 = false;
                                                    isStrechedDropDown5 = false;
                                                    isStrechedDropDown6 = false;
                                                    isStrechedDropDown =
                                                        !isStrechedDropDown;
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
                                                              provinciTextControl,
                                                            ),
                                                          ),
                                                        ),
                                                        GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown =
                                                                    !isStrechedDropDown;
                                                              });
                                                            },
                                                            child: Image.asset(
                                                              isStrechedDropDown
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
                                                expand: isStrechedDropDown,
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
                                                              provinceList
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(provinceList[
                                                                        index]
                                                                    .description
                                                                    .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    groupValue,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue =
                                                                        val!;
                                                                    provinciTextControl = provinceList[
                                                                            index]
                                                                        .description
                                                                        .toString();
                                                                    groupValueProvinceCode =
                                                                        provinceList[index]
                                                                            .code
                                                                            .toString();
                                                                    setState(
                                                                        () {
                                                                      municipioModel =
                                                                          [];
                                                                      municipioTypeControllerText =
                                                                          'Selecione o município';
                                                                      // groupValue1 =0;
                                                                    });

                                                                    getMunicipio(
                                                                        groupValueProvinceCode);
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
                                            muniLoading
                                                ? 'Carregando município'
                                                : 'Município'),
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
                                                    isStrechedDropDown = false;
                                                    isStrechedDropDown2 = false;
                                                    isStrechedDropDown3 = false;
                                                    isStrechedDropDown4 = false;
                                                    isStrechedDropDown5 = false;
                                                    isStrechedDropDown6 = false;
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
                                                              municipioTypeControllerText,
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
                                                          itemCount:
                                                              municipioModel
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(municipioModel[
                                                                        index]
                                                                    .nomeMunicipio
                                                                    .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    groupValue1,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue1 =
                                                                        val!;
                                                                    municipioTypeControllerText = municipioModel[
                                                                            index]
                                                                        .nomeMunicipio
                                                                        .toString();
                                                                    // if (municipioTypeControllerText ==
                                                                    //     'Inhambane') {
                                                                    //   groupValueMunCode =
                                                                    //       '41';
                                                                    // } else {
                                                                    //   groupValueMunCode =
                                                                    //       '48';
                                                                    // }
                                                                    bairroModel =
                                                                        [];
                                                                    groupValueMunCode = municipioModel[
                                                                            index]
                                                                        .idMunicipio
                                                                        .toString();
                                                                    getBairros(municipioModel[
                                                                            index]
                                                                        .idMunicipio);
                                                                    getTAEAssets(
                                                                        municipioModel[index]
                                                                            .idMunicipio);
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
                                                    isStrechedDropDown1 = false;
                                                    isStrechedDropDown2 = false;
                                                    isStrechedDropDown = false;
                                                    isStrechedDropDown4 = false;
                                                    isStrechedDropDown5 = false;
                                                    isStrechedDropDown6 = false;
                                                    isStrechedDropDown3 =
                                                        !isStrechedDropDown3;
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
                                                                isStrechedDropDown3 =
                                                                    !isStrechedDropDown3;
                                                              });
                                                            },
                                                            child: Image.asset(
                                                              isStrechedDropDown3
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
                                                expand: isStrechedDropDown3,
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
                                                                    groupValue3,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue3 =
                                                                        val!;
                                                                    bairroTextControl = bairroModel[
                                                                            index]
                                                                        .nomeBairro
                                                                        .toString();
                                                                    bairroController
                                                                        .text = bairroModel[
                                                                            index]
                                                                        .nomeBairro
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
                                    SizedBox(
                                      height: height * 0.02,
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        CustomInput().defaultFormInputLabal(
                                            'Equivalente a:'),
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
                                                    isStrechedDropDown2 = false;
                                                    isStrechedDropDown3 = false;
                                                    isStrechedDropDown = false;
                                                    isStrechedDropDown5 = false;
                                                    isStrechedDropDown6 = false;
                                                    isStrechedDropDown4 =
                                                        !isStrechedDropDown4;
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
                                                              zoneEquivalentTextControl,
                                                            ),
                                                          ),
                                                        ),
                                                        GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown4 =
                                                                    !isStrechedDropDown4;
                                                              });
                                                            },
                                                            child: Image.asset(
                                                              isStrechedDropDown4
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
                                                expand: isStrechedDropDown4,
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
                                                              equivalentTo
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(equivalentTo[
                                                                        index]
                                                                    .description
                                                                    .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    groupValue4,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue4 =
                                                                        val!;
                                                                    equivalentTextID =
                                                                        equivalentTo[index]
                                                                            .id
                                                                            .toString();
                                                                    zoneEquivalentTextControl = equivalentTo[
                                                                            index]
                                                                        .description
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
                                    SizedBox(
                                      height: height * 0.02,
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        CustomInput().defaultFormInputLabal(
                                            'Área ocupada'),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                            height,
                                            width,
                                            areaOcupadaTextController,
                                            'number',
                                            255)
                                      ],
                                    ),
                                    SizedBox(
                                      height: height * 0.02,
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        CustomInput().defaultFormInputLabal(
                                            'Tipo de empresa'),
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
                                                    isStrechedDropDown2 = false;
                                                    isStrechedDropDown3 = false;
                                                    isStrechedDropDown = false;
                                                    isStrechedDropDown4 = false;
                                                    isStrechedDropDown6 = false;
                                                    isStrechedDropDown5 =
                                                        !isStrechedDropDown5;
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
                                                              companyTypeTextControl,
                                                            ),
                                                          ),
                                                        ),
                                                        GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown4 =
                                                                    !isStrechedDropDown4;
                                                              });
                                                            },
                                                            child: Image.asset(
                                                              isStrechedDropDown5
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
                                                expand: isStrechedDropDown5,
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
                                                              companyTypeList
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(companyTypeList[
                                                                        index]
                                                                    .description
                                                                    .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    groupValue5,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue5 =
                                                                        val!;
                                                                    companyTypeTextID =
                                                                        companyTypeList[index]
                                                                            .id
                                                                            .toString();
                                                                    companyTypeTextControl = companyTypeList[
                                                                            index]
                                                                        .description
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
                                    SizedBox(
                                      height: height * 0.02,
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        CustomInput().defaultFormInputLabal(
                                            'Tipo de actividade'),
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
                                                    isStrechedDropDown2 = false;
                                                    isStrechedDropDown3 = false;
                                                    isStrechedDropDown = false;
                                                    isStrechedDropDown4 = false;
                                                    isStrechedDropDown5 = false;
                                                    isStrechedDropDown6 =
                                                        !isStrechedDropDown6;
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
                                                              activityTypeTextControl,
                                                            ),
                                                          ),
                                                        ),
                                                        GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown6 =
                                                                    !isStrechedDropDown6;
                                                              });
                                                            },
                                                            child: Image.asset(
                                                              isStrechedDropDown6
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
                                                expand: isStrechedDropDown6,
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
                                                              activityTypeList
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(activityTypeList[
                                                                        index]
                                                                    .description
                                                                    .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    groupValue6,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue6 =
                                                                        val!;
                                                                    activityTypeTextID =
                                                                        activityTypeList[index]
                                                                            .id
                                                                            .toString();
                                                                    activityTypeTextControl = activityTypeList[
                                                                            index]
                                                                        .description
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
                                    SizedBox(
                                      height: height * 0.02,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          CustomInput().defaultFormInputLabal(
                                              'Tipo de valor de actividade'),
                                          SizedBox(height: height * 0.003),
                                          ToggleButtons(
                                            direction: vertical
                                                ? Axis.vertical
                                                : Axis.horizontal,
                                            onPressed: (int index) {
                                              setState(() {
                                                isCalculatedTypeStipulatedValue =
                                                    index == 0 ? false : true;
                                                stringTypeStipulatedID =
                                                    index.toString();
                                                stringTypeStipulatedValue =
                                                    index == 0
                                                        ? 'Calculado'
                                                        : 'Estipulado';
                                                print(
                                                    "Verify selected fiedl ${index}");
                                                for (int i = 0;
                                                    i <
                                                        _selectedTypeStipulatedValue
                                                            .length;
                                                    i++) {
                                                  // if(i == index){
                                                  //   print("Verify selected fiedl ${getValueType[i]}")
                                                  // }

                                                  _selectedTypeStipulatedValue[
                                                      i] = i == index;
                                                }
                                              });
                                            },
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(8)),
                                            selectedBorderColor:
                                                DefaultAppTheme.baseColor,
                                            selectedColor: Colors.white,
                                            fillColor:
                                                DefaultAppTheme.baseColor,
                                            color:
                                                DefaultAppTheme.titleTextColor,
                                            constraints: const BoxConstraints(
                                              minHeight: 40.0,
                                              minWidth: 80.0,
                                            ),
                                            isSelected:
                                                _selectedTypeStipulatedValue,
                                            children: getValueType,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: height * 0.02,
                                    ),
                                    isCalculatedTypeStipulatedValue
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              CustomInput()
                                                  .defaultFormInputLabal(
                                                      'Indique o valor'),
                                              SizedBox(height: height * 0.003),
                                              CustomInput().defaultFormInput(
                                                  height,
                                                  width,
                                                  activityValueTypeControler,
                                                  'number',
                                                  255)
                                            ],
                                          )
                                        : SizedBox.shrink(),
                                  ],
                                ),
                ),
              ),
              SizedBox(
                height: height * 0.05,
              ),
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
                                          animatedHeight = 0;
                                          animatedHeightForm = 0.8;
                                          confimationPage = false;
                                          savedError = false;
                                          savedSuccess = false;
                                        })
                                      : confimationPage
                                          ? sendTAEData()
                                          : setState(() {
                                              confimationPage = true;
                                              animatedHeight = 0.5;
                                              animatedHeightForm = 0;
                                            })
                              : const SizedBox.shrink();
                        },
                      ),
                    ),
            ],
          ),
        )));
  }

  getBairros(municipio) async {
    setState(() {
      bairroTextControl = 'Selecione o bairro';
      bairroLoading = true;
    });
    var data = <String, dynamic>{};
    data['municipio'] = municipio;
    var resp = await GenericRequest().getBairro(data);
    var jsonData = jsonDecode(resp);

    if (jsonData.containsKey('data')) {
      setState(() {
        jsonData['data']
            .forEach((item) => bairroModel.add(BairroModel.fromJson(item)));
        bairroLoading = false;
      });
    } else {
      var snackBar = CustomSnackBar().errorSnackBar(jsonData['message']);
      showSnackBar(snackBar);
    }
  }

  getTAEAssets(municipio) async {
    var data = <String, dynamic>{};
    data['municipio'] = municipio;
    data['request_type'] = 'company_type';
    var resp = await GenericRequest().getTAEAssets(data);
    var respData = jsonDecode(resp);
    print("Verify activity type ${respData['activity_type']}");
    setState(() {
      respData['company_types'].forEach(
          (item) => companyTypeList.add(CompanyTypeModel.fromJson(item)));
      respData['activity_type'].forEach(
          (item) => activityTypeList.add(ActivityTypeModel.fromJson(item)));
      respData['equivalent_to'].forEach(
          (item) => equivalentTo.add(EquivalentToModel.fromJson(item)));
    });
  }

  getMunicipio(province) async {
    setState(() {
      muniLoading = true;
    });
    var data = <String, dynamic>{};
    data['province'] = province;

    var resp = await GenericRequest().getMunicipio(data);
    var jsonData = jsonDecode(resp);
    print("Show municipios $jsonData");

    setState(() {
      jsonData['data']
          .forEach((item) => municipioModel.add(MunicipioModel.fromJson(item)));
      muniLoading = false;
    });
  }

  bool validadeFormFields() {
    if (bairroController.text.isEmpty ||
        groupValueMunCode.isEmpty ||
        groupValueProvinceCode.isEmpty ||
        activityTypeTextID.isEmpty ||
        companyTypeTextID.isEmpty ||
        areaOcupadaTextController.text.isEmpty ||
        equivalentTextID.isEmpty) {
      var snackBar =
          CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos');
      showSnackBar(snackBar);
      return false;
    } else {
      print("Valid fields ");
      if (isCalculatedTypeStipulatedValue == true &&
          activityValueTypeControler.text.isEmpty) {
        var snackBar = CustomSnackBar()
            .errorSnackBar('Por favor, preencha todos os campos');
        showSnackBar(snackBar);
        return false;
      } else {
        return true;
      }
    }
  }

  showSnackBar(snackBar) {
    // widget.snakBarKey.currentState!.showSnackBar(snackBar);
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  sendTAEData() async {
    if (validadeFormFields()) {
      setState(() {
        loading = true;
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var formVersion = prefs.getInt(PreferencesKeys.taeFormVersionKey);
      var nic = prefs.getString(PreferencesKeys.userNic);
      var agente = prefs.getString(PreferencesKeys.stmUserId);
      var data = <String, dynamic>{};
      data['provincia'] = groupValueProvinceCode;
      data['municipio'] = groupValueMunCode;
      data['agente'] = agente;
      data['bairro'] = bairroController.text;
      data['zona'] = equivalentTextID;
      data['area_ocupada'] = areaOcupadaTextController.text;
      data['tipo_empresa'] = companyTypeTextID;
      data['contribuinte'] = nic;
      data['tipo_atv'] = activityTypeTextID;
      data['tipo_valor'] = stringTypeStipulatedID;
      data['valor_estipulado'] = activityValueTypeControler.text;
      data['form_id'] = UUIDService().formID(formVersion!);
      var resp = await GenericRequest().sendTAEForm(data);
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
  }

  getProvinceAssets() async {
    setState(() {
      provinceLoading = true;
    });
    var resp = await GenericRequest().getProvinceAssets();
    var respData = jsonDecode(resp);

    setState(() {
      respData
          .forEach((item) => provinceList.add(ProvinceModel.fromJson(item)));
      provinceLoading = false;
    });
  }
}
