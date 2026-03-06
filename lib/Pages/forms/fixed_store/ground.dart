import 'dart:convert';

import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/finalidade.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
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
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GroundFormPage extends StatefulWidget {
  const GroundFormPage({super.key});

  @override
  State<GroundFormPage> createState() => _GroundFormPageState();
}

List<String> _list = ["Gaza", 'Inhambane', 'Manica'];

class _GroundFormPageState extends State<GroundFormPage> {
  TextEditingController area_do_talhaoController = TextEditingController();
  TextEditingController bairroController = TextEditingController();

  List<FinalidadeModel> finalidadeList = [];
  List<MunicipioModel> municipioModel = [];
  List<BairroModel> bairroModel = [];
  List<ProvinceModel> provinceList = [];

  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String bairroTextControl = 'Selecione o bairro';
  String purposeRopertyControllerText = 'Selecione Finalidade';
  String groupValueProvinceCode = '';
  String groupValueMunCode = '';
  String purposeRopertyControllerTextValue = '';

  bool savedError = false;
  bool savedSuccess = false;
  bool confimationPage = false;
  bool loading = false;
  bool isStrechedDropDown = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown3 = false;
  bool assetsLoading = false;
  bool bairroLoading = false;
  bool muniLoading = false;
  bool provinceLoading = false;

  double locationLat = 0;
  double locationLog = 0;
  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  int? groupValue;
  int? groupValue1;
  int? groupValue2;
  int? groupValue3;

  @override
  void initState() {
    // TODO: implement initState
    getProvinceAssets();
    getAssets();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        appBar: DefaultAppBar.basic(context, StringsConst.groundTitle),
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
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                                          style: DefaultAppTheme()
                                              .descriptionSizedTextStyle(15.0),
                                          textAlign: TextAlign.center,
                                        )
                                      ],
                                    )
                                  : confimationPage
                                      ? AnimatedOpacity(
                                          opacity: confimationPage ? 1.0 : 0.0,
                                          duration: const Duration(seconds: 1),
                                          child: Padding(
                                              padding: EdgeInsets.only(
                                                  left: 10, right: 10, top: 10),
                                              child: Column(children: [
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
                                                                animatedHeight =
                                                                    0;
                                                                animatedHeightForm =
                                                                    0.8;
                                                                confimationPage =
                                                                    false;
                                                              });
                                                      },
                                                      child: Image.asset(
                                                        IconApp.editIcon,
                                                        height: 20,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: height * 0.02,
                                                ),
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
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
                                                      MainAxisAlignment
                                                          .spaceBetween,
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
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "Bairro:",
                                                      style: DefaultAppTheme()
                                                          .titleTextStyle(),
                                                    ),
                                                    Text(
                                                      bairroTextControl,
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
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "Finalidade:",
                                                      style: DefaultAppTheme()
                                                          .titleTextStyle(),
                                                    ),
                                                    Text(
                                                      purposeRopertyControllerText,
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
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "Área do Talhão:",
                                                      style: DefaultAppTheme()
                                                          .titleTextStyle(),
                                                    ),
                                                    Text(
                                                      area_do_talhaoController
                                                          .text,
                                                      style: DefaultAppTheme()
                                                          .titleTextStyle(),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: height * 0.02,
                                                ),
                                              ])))
                                      : AnimatedOpacity(
                                          opacity: confimationPage ? 0.0 : 1.0,
                                          duration:
                                              const Duration(seconds: 900),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: <Widget>[
                                                Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      CustomInput()
                                                          .defaultFormInputLabal(
                                                              provinceLoading
                                                                  ? 'Carregando província'
                                                                  : 'Província'),
                                                      SizedBox(
                                                          height:
                                                              height * 0.003),
                                                      Container(
                                                        decoration:
                                                            BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(10),
                                                          color: DefaultAppTheme
                                                              .bgInputColor,
                                                        ),
                                                        child: Column(
                                                          children: [
                                                            GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  isStrechedDropDown1 =
                                                                      false;
                                                                  isStrechedDropDown2 =
                                                                      false;
                                                                  isStrechedDropDown3 =
                                                                      false;
                                                                  isStrechedDropDown =
                                                                      !isStrechedDropDown;
                                                                });
                                                              },
                                                              child: Container(
                                                                  height:
                                                                      height *
                                                                          0.060,
                                                                  width: double
                                                                      .infinity,
                                                                  padding: EdgeInsets
                                                                      .only(
                                                                          right:
                                                                              10),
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
                                                                        child:
                                                                            Padding(
                                                                          padding: const EdgeInsets
                                                                              .symmetric(
                                                                              horizontal: 20,
                                                                              vertical: 10),
                                                                          child:
                                                                              Text(
                                                                            provinciTextControl,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              isStrechedDropDown = !isStrechedDropDown;
                                                                            });
                                                                          },
                                                                          child:
                                                                              Image.asset(
                                                                            isStrechedDropDown
                                                                                ? IconApp.arrowUpCircle
                                                                                : IconApp.arrowDownCircle,
                                                                            height:
                                                                                20,
                                                                          )),
                                                                    ],
                                                                  )),
                                                            ),
                                                            ExpandedSection(
                                                              expand:
                                                                  isStrechedDropDown,
                                                              height: 100,
                                                              child:
                                                                  MyScrollbar(
                                                                builder: (context, scrollController2) => ListView
                                                                    .builder(
                                                                        padding:
                                                                            EdgeInsets.all(
                                                                                0),
                                                                        controller:
                                                                            scrollController2,
                                                                        shrinkWrap:
                                                                            true,
                                                                        itemCount:
                                                                            provinceList
                                                                                .length,
                                                                        itemBuilder:
                                                                            (context,
                                                                                index) {
                                                                          return RadioListTile(
                                                                              title: Text(provinceList[index].description.toString()),
                                                                              value: index,
                                                                              groupValue: groupValue,
                                                                              onChanged: (val) {
                                                                                setState(() {
                                                                                  groupValue = val!;
                                                                                  provinciTextControl = provinceList[index].description.toString();
                                                                                  groupValueProvinceCode = provinceList[index].code.toString();

                                                                                  // if (provinciTextControl == 'Inhambane') {
                                                                                  //   setState(() {
                                                                                  //     groupValueProvinceCode = '10';
                                                                                  //   });
                                                                                  // } else if (provinciTextControl == 'Manica') {
                                                                                  //   // bairroList =
                                                                                  //   //     Bairros()
                                                                                  //   //         .chimoio();
                                                                                  //   // municipio_area =
                                                                                  //   //     [
                                                                                  //   //   'Chimoio',
                                                                                  //   // ];
                                                                                  //   setState(() {
                                                                                  //     groupValueMunCode = '1';
                                                                                  //     groupValueProvinceCode = '1';
                                                                                  //   });
                                                                                  //   // // municipioTypeControllerText =
                                                                                  //   // //     'Chimoio';
                                                                                  // } else {
                                                                                  //   setState(() {
                                                                                  //     // groupValueProvinceCode =
                                                                                  //     //   '1';
                                                                                  //     // bairroList =
                                                                                  //     //     Bairros()
                                                                                  //     //         .chokwe();
                                                                                  //     // municipio_area =
                                                                                  //     //     [
                                                                                  //     //   "Chokwe",
                                                                                  //     // ];
                                                                                  //     // // municipioTypeControllerText =
                                                                                  //     // //     'Chokwé';
                                                                                  //     groupValueMunCode = '11';
                                                                                  //     groupValueProvinceCode = '11';
                                                                                  //   });
                                                                                  // }
                                                                                  setState(() {
                                                                                    municipioModel = [];
                                                                                    municipioTypeControllerText = 'Selecione o município';
                                                                                    // groupValue1 = 0;
                                                                                  });

                                                                                  getMunicipio(groupValueProvinceCode);
                                                                                });
                                                                              });
                                                                        }),
                                                              ),
                                                            )
                                                          ],
                                                        ),
                                                      ),
                                                    ]),
                                                SizedBox(height: height * 0.01),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    CustomInput()
                                                        .defaultFormInputLabal(
                                                            muniLoading
                                                                ? 'Carregando município'
                                                                : 'Município'),
                                                    SizedBox(
                                                        height: height * 0.003),
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        color: DefaultAppTheme
                                                            .bgInputColor,
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown =
                                                                    false;
                                                                isStrechedDropDown2 =
                                                                    false;
                                                                isStrechedDropDown3 =
                                                                    false;
                                                                isStrechedDropDown1 =
                                                                    !isStrechedDropDown1;
                                                              });
                                                            },
                                                            child: Container(
                                                                height: height *
                                                                    0.060,
                                                                width: double
                                                                    .infinity,
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        right:
                                                                            10),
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
                                                                      child:
                                                                          Padding(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                20,
                                                                            vertical:
                                                                                10),
                                                                        child:
                                                                            Text(
                                                                          municipioTypeControllerText,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    GestureDetector(
                                                                        onTap:
                                                                            () {
                                                                          setState(
                                                                              () {
                                                                            isStrechedDropDown1 =
                                                                                !isStrechedDropDown1;
                                                                          });
                                                                        },
                                                                        child: Image
                                                                            .asset(
                                                                          isStrechedDropDown1
                                                                              ? IconApp.arrowUpCircle
                                                                              : IconApp.arrowDownCircle,
                                                                          height:
                                                                              20,
                                                                        )),
                                                                  ],
                                                                )),
                                                          ),
                                                          ExpandedSection(
                                                            expand:
                                                                isStrechedDropDown1,
                                                            height: 100,
                                                            child: MyScrollbar(
                                                              builder: (context, scrollController2) => ListView
                                                                  .builder(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              0),
                                                                      controller:
                                                                          scrollController2,
                                                                      shrinkWrap:
                                                                          true,
                                                                      itemCount:
                                                                          municipioModel
                                                                              .length,
                                                                      itemBuilder:
                                                                          (context,
                                                                              index) {
                                                                        return RadioListTile(
                                                                            title: Text(municipioModel[index]
                                                                                .nomeMunicipio
                                                                                .toString()),
                                                                            value:
                                                                                index,
                                                                            groupValue:
                                                                                groupValue1,
                                                                            onChanged:
                                                                                (val) {
                                                                              setState(() {
                                                                                groupValue1 = val!;
                                                                                municipioTypeControllerText = municipioModel[index].nomeMunicipio.toString();
                                                                                // if (municipioTypeControllerText ==
                                                                                //     'Inhambane') {
                                                                                //   groupValueMunCode =
                                                                                //       '41';
                                                                                // } else {
                                                                                //   groupValueMunCode =
                                                                                //       '48';
                                                                                // }
                                                                                bairroModel = [];
                                                                                groupValueMunCode = municipioModel[index].idMunicipio.toString();
                                                                                getBairros(municipioModel[index].idMunicipio);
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
                                                    CustomInput()
                                                        .defaultFormInputLabal(
                                                            bairroLoading
                                                                ? 'Carregando bairos'
                                                                : 'Bairro'),
                                                    SizedBox(
                                                        height: height * 0.003),
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        color: DefaultAppTheme
                                                            .bgInputColor,
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown1 =
                                                                    false;
                                                                isStrechedDropDown2 =
                                                                    false;
                                                                isStrechedDropDown =
                                                                    false;
                                                                isStrechedDropDown3 =
                                                                    !isStrechedDropDown3;
                                                              });
                                                            },
                                                            child: Container(
                                                                height: height *
                                                                    0.060,
                                                                width: double
                                                                    .infinity,
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        right:
                                                                            10),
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
                                                                      child:
                                                                          Padding(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                20,
                                                                            vertical:
                                                                                10),
                                                                        child:
                                                                            Text(
                                                                          bairroTextControl,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    GestureDetector(
                                                                        onTap:
                                                                            () {
                                                                          setState(
                                                                              () {
                                                                            isStrechedDropDown3 =
                                                                                !isStrechedDropDown3;
                                                                          });
                                                                        },
                                                                        child: Image
                                                                            .asset(
                                                                          isStrechedDropDown3
                                                                              ? IconApp.arrowUpCircle
                                                                              : IconApp.arrowDownCircle,
                                                                          height:
                                                                              20,
                                                                        )),
                                                                  ],
                                                                )),
                                                          ),
                                                          ExpandedSection(
                                                            expand:
                                                                isStrechedDropDown3,
                                                            height: 100,
                                                            child: MyScrollbar(
                                                              builder: (context, scrollController2) => ListView
                                                                  .builder(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              0),
                                                                      controller:
                                                                          scrollController2,
                                                                      shrinkWrap:
                                                                          true,
                                                                      itemCount:
                                                                          bairroModel
                                                                              .length,
                                                                      itemBuilder:
                                                                          (context,
                                                                              index) {
                                                                        return RadioListTile(
                                                                            title: Text(bairroModel[index]
                                                                                .nomeBairro
                                                                                .toString()),
                                                                            value:
                                                                                index,
                                                                            groupValue:
                                                                                groupValue3,
                                                                            onChanged:
                                                                                (val) {
                                                                              setState(() {
                                                                                groupValue3 = val!;
                                                                                bairroTextControl = bairroModel[index].nomeBairro.toString();
                                                                                bairroController.text = bairroModel[index].nomeBairro.toString();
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
                                                    CustomInput()
                                                        .defaultFormInputLabal(
                                                            assetsLoading
                                                                ? "Carrengando dados"
                                                                : 'Finalidade'),
                                                    SizedBox(
                                                        height: height * 0.003),
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        color: DefaultAppTheme
                                                            .bgInputColor,
                                                      ),
                                                      child: Column(
                                                        children: [
                                                          GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                isStrechedDropDown1 =
                                                                    false;
                                                                isStrechedDropDown =
                                                                    false;
                                                                isStrechedDropDown3 =
                                                                    false;
                                                                isStrechedDropDown2 =
                                                                    !isStrechedDropDown2;
                                                              });
                                                            },
                                                            child: Container(
                                                                height: height *
                                                                    0.060,
                                                                width: double
                                                                    .infinity,
                                                                padding: EdgeInsets
                                                                    .only(
                                                                        right:
                                                                            10),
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
                                                                      child:
                                                                          Padding(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                20,
                                                                            vertical:
                                                                                10),
                                                                        child:
                                                                            Text(
                                                                          purposeRopertyControllerText,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    GestureDetector(
                                                                        onTap:
                                                                            () {
                                                                          setState(
                                                                              () {
                                                                            isStrechedDropDown2 =
                                                                                !isStrechedDropDown2;
                                                                          });
                                                                        },
                                                                        child: Image
                                                                            .asset(
                                                                          isStrechedDropDown2
                                                                              ? IconApp.arrowUpCircle
                                                                              : IconApp.arrowDownCircle,
                                                                          height:
                                                                              20,
                                                                        )),
                                                                  ],
                                                                )),
                                                          ),
                                                          ExpandedSection(
                                                            expand:
                                                                isStrechedDropDown2,
                                                            height: 100,
                                                            child: MyScrollbar(
                                                              builder: (context, scrollController2) => ListView
                                                                  .builder(
                                                                      padding:
                                                                          EdgeInsets.all(
                                                                              0),
                                                                      controller:
                                                                          scrollController2,
                                                                      shrinkWrap:
                                                                          true,
                                                                      itemCount:
                                                                          finalidadeList
                                                                              .length,
                                                                      itemBuilder:
                                                                          (context,
                                                                              index) {
                                                                        return RadioListTile(
                                                                            title: Text(finalidadeList[index]
                                                                                .description
                                                                                .toString()),
                                                                            value:
                                                                                index,
                                                                            groupValue:
                                                                                groupValue2,
                                                                            onChanged:
                                                                                (val) {
                                                                              setState(() {
                                                                                groupValue2 = val!;
                                                                                purposeRopertyControllerText = finalidadeList[index].description.toString();
                                                                                purposeRopertyControllerTextValue = finalidadeList[index].description.toString();
                                                                              });
                                                                            });
                                                                      }),
                                                            ),
                                                          )
                                                        ],
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        height: height * 0.01),
                                                    CustomInput()
                                                        .defaultFormInputLabal(
                                                            'Área do Talhão'),
                                                    SizedBox(
                                                        height: height * 0.003),
                                                    CustomInput().defaultFormInput(
                                                        height,
                                                        width,
                                                        area_do_talhaoController,
                                                        'number',
                                                        4),
                                                  ],
                                                ),
                                              ])))),
                  SizedBox(height: height * 0.02),
                  savedSuccess
                      ? SizedBox.shrink()
                      : SizedBox(
                          width: width * 1,
                          child: ElevatedButton.icon(
                            icon: const SizedBox.shrink(),
                            style: DefaultAppTheme().buttonFormStyle(),
                            label: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 10, 20, 10),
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
                              validateFormFields()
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
                                              ? sendFormData()
                                              : setState(() {
                                                  confimationPage = true;
                                                  animatedHeight = 0.5;
                                                  animatedHeightForm = 0;
                                                })
                                  : const SizedBox();
                            },
                          ),
                        ),
                ]))));
  }

  sendFormData() async {
    if (validateFormFields()) {
      setState(() {
        loading = true;
      });
      await trackLocation();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var formVersion = prefs.getInt(PreferencesKeys.taeFormVersionKey);
      var nic = prefs.getString(PreferencesKeys.userNic);
      var agente = prefs.getString(PreferencesKeys.stmUserId);
      var formData = <String, dynamic>{};
      formData['provincia'] = groupValueProvinceCode;
      formData['municipio'] = groupValueMunCode;
      formData['bairro'] = bairroController.text;
      formData['area_talhao'] = area_do_talhaoController.text;
      formData['contribuinte'] = nic;
      formData['finalidade'] = purposeRopertyControllerTextValue;
      formData['latitude'] = locationLat;
      formData['longitude'] = locationLog;
      formData['agente'] = agente;
      formData['form_id'] = UUIDService().formID(formVersion!);
      var resp = await GenericRequest().saveGround(formData);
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
      // print("Done Save Form $resp");
    }
  }

  validateFormFields() {
    if (groupValueProvinceCode.isEmpty ||
        groupValueProvinceCode.isEmpty ||
        groupValueMunCode.isEmpty ||
        bairroController.text.isEmpty ||
        area_do_talhaoController.text.isEmpty ||
        purposeRopertyControllerTextValue.isEmpty) {
      var snackBar =
          CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos');
      showSnackBar(snackBar);
      return false;
    } else {
      return true;
    }
  }

  getAssets() async {
    setState(() {
      assetsLoading = true;
    });
    var resp = await GenericRequest().getFormAssets();
    var jsonResp = jsonDecode(resp);
    setState(() {
      jsonResp.forEach(
          (item) => finalidadeList.add(FinalidadeModel.fromJson(item)));
    });
    setState(() {
      assetsLoading = false;
    });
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

  getMunicipio(province) async {
    setState(() {
      muniLoading = true;
    });
    var data = <String, dynamic>{};
    data['province'] = province;
    var resp = await GenericRequest().getMunicipio(data);
    var jsonData = jsonDecode(resp);

    setState(() {
      jsonData['data']
          .forEach((item) => municipioModel.add(MunicipioModel.fromJson(item)));
      muniLoading = false;
    });
  }

  showSnackBar(snackBar) {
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
