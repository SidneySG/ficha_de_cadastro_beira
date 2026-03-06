import 'dart:convert';

import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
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
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransportForm extends StatefulWidget {
  const TransportForm({super.key});

  @override
  State<TransportForm> createState() => _TransportFormState();
}

class _TransportFormState extends State<TransportForm> {
  TextEditingController bairroController = TextEditingController();
  TextEditingController carBrandController = TextEditingController();
  TextEditingController carModelController = TextEditingController();
  TextEditingController carChassiNumberController = TextEditingController();
  TextEditingController carRegistrationController = TextEditingController();
  TextEditingController carOwnerController = TextEditingController();
  TextEditingController carDriverController = TextEditingController();
  TextEditingController carOwnerContactController = TextEditingController();
  TextEditingController carDriverContactController = TextEditingController();
  TextEditingController capacityController = TextEditingController();
  TextEditingController rotaController = TextEditingController();
  String groupValueProvinceCode = '';
  String groupValueMunCode = '';
  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String bairroTextControl = 'Selecione o bairro';

  List<MunicipioModel> municipioModel = [];
  List<BairroModel> bairroModel = [];
  List<ProvinceModel> provinceList = [];

  bool bairroLoading = false;
  bool muniLoading = false;
  bool provinceLoading = false;
  bool loading = false;
  bool confimationPage = false;
  bool savedSuccess = false;
  bool savedError = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown = false;

  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  int? groupValue;
  int? groupValue1;
  int? groupValue2;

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
      appBar: DefaultAppBar.basic(context, StringsConst.veiculosDescription),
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
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  "Marca:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carBrandController.text,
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
                                                  "Modelo:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carModelController.text,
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
                                                  "Número de Chassi:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carChassiNumberController
                                                      .text,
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
                                                  "Matrícula:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carRegistrationController
                                                      .text,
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
                                                  "Proprietário:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carOwnerController.text,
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
                                                  "Motorista:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carDriverController.text,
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
                                                  "Contacto:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carOwnerContactController
                                                      .text,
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
                                                  "Contacto do Motorista:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  carDriverContactController
                                                      .text,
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
                                                  "Rota:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  rotaController.text,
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
                                                  "Lotação:",
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                                Text(
                                                  capacityController.text,
                                                  style: DefaultAppTheme()
                                                      .titleTextStyle(),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: height * 0.02,
                                            ),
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
                                                            !isStrechedDropDown;
                                                      });
                                                    },
                                                    child: Container(
                                                        height: height * 0.060,
                                                        width: double.infinity,
                                                        padding:
                                                            EdgeInsets.only(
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
                                                                padding: const EdgeInsets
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
                                                                    setState(
                                                                        () {
                                                                      isStrechedDropDown1 =
                                                                          false;
                                                                      isStrechedDropDown2 =
                                                                          false;
                                                                      isStrechedDropDown =
                                                                          !isStrechedDropDown;
                                                                    });
                                                                  });
                                                                },
                                                                child:
                                                                    Image.asset(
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
                                                                  EdgeInsets
                                                                      .all(0),
                                                              controller:
                                                                  scrollController2,
                                                              shrinkWrap: true,
                                                              itemCount:
                                                                  provinceList
                                                                      .length,
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                return RadioListTile(
                                                                    title: Text(provinceList[
                                                                            index]
                                                                        .description
                                                                        .toString()),
                                                                    value:
                                                                        index,
                                                                    groupValue:
                                                                        groupValue,
                                                                    onChanged:
                                                                        (val) {
                                                                      setState(
                                                                          () {
                                                                        groupValue =
                                                                            val!;
                                                                        provinciTextControl = provinceList[index]
                                                                            .description
                                                                            .toString();
                                                                        groupValueProvinceCode = provinceList[index]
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
                                                        isStrechedDropDown1 =
                                                            !isStrechedDropDown1;
                                                      });
                                                    },
                                                    child: Container(
                                                        height: height * 0.060,
                                                        width: double.infinity,
                                                        padding:
                                                            EdgeInsets.only(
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
                                                                padding: const EdgeInsets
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
                                                                    setState(
                                                                        () {
                                                                      isStrechedDropDown =
                                                                          false;
                                                                      isStrechedDropDown2 =
                                                                          false;
                                                                      isStrechedDropDown1 =
                                                                          !isStrechedDropDown1;
                                                                    });
                                                                  });
                                                                },
                                                                child:
                                                                    Image.asset(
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
                                                                  EdgeInsets
                                                                      .all(0),
                                                              controller:
                                                                  scrollController2,
                                                              shrinkWrap: true,
                                                              itemCount:
                                                                  municipioModel
                                                                      .length,
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                return RadioListTile(
                                                                    title: Text(municipioModel[
                                                                            index]
                                                                        .nomeMunicipio
                                                                        .toString()),
                                                                    value:
                                                                        index,
                                                                    groupValue:
                                                                        groupValue1,
                                                                    onChanged:
                                                                        (val) {
                                                                      setState(
                                                                          () {
                                                                        groupValue1 =
                                                                            val!;
                                                                        municipioTypeControllerText = municipioModel[index]
                                                                            .nomeMunicipio
                                                                            .toString();
                                                                        bairroModel =
                                                                            [];
                                                                        groupValueMunCode = municipioModel[index]
                                                                            .idMunicipio
                                                                            .toString();
                                                                        getBairros(
                                                                            municipioModel[index].idMunicipio);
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
                                                        isStrechedDropDown2 =
                                                            !isStrechedDropDown2;
                                                      });
                                                    },
                                                    child: Container(
                                                        height: height * 0.060,
                                                        width: double.infinity,
                                                        padding:
                                                            EdgeInsets.only(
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
                                                                padding: const EdgeInsets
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
                                                                        false;
                                                                    isStrechedDropDown =
                                                                        false;
                                                                    isStrechedDropDown2 =
                                                                        !isStrechedDropDown2;
                                                                  });
                                                                },
                                                                child:
                                                                    Image.asset(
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
                                                                  EdgeInsets.all(
                                                                      0),
                                                              controller:
                                                                  scrollController2,
                                                              shrinkWrap: true,
                                                              itemCount:
                                                                  bairroModel
                                                                      .length,
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                return RadioListTile(
                                                                    title: Text(bairroModel[
                                                                            index]
                                                                        .nomeBairro
                                                                        .toString()),
                                                                    value:
                                                                        index,
                                                                    groupValue:
                                                                        groupValue2,
                                                                    onChanged:
                                                                        (val) {
                                                                      setState(
                                                                          () {
                                                                        groupValue2 =
                                                                            val!;
                                                                        bairroTextControl = bairroModel[index]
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
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal('Marca'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          carBrandController,
                                          'text',
                                          255,
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal('Modelo'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          carModelController,
                                          'text',
                                          255,
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal(
                                                  'Número de Chassi'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          carChassiNumberController,
                                          'text',
                                          255,
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal(
                                                  'Matrícula'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          carRegistrationController,
                                          'text',
                                          255,
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal(
                                                  'Proprietário'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          carOwnerController,
                                          'text',
                                          255,
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal(
                                                  'Motorista'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          carDriverController,
                                          'text',
                                          255,
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal(
                                                  'Contacto'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().formInputWithStringPrefix(
                                            height,
                                            width,
                                            carOwnerContactController,
                                            'number',
                                            '+258 '),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal(
                                                  'Contacto do motorista'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().formInputWithStringPrefix(
                                            height,
                                            width,
                                            carDriverContactController,
                                            'number',
                                            '+258 '),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                            alignment: Alignment.centerLeft,
                                            child: CustomInput()
                                                .defaultFormInputLabal('Rota')),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          rotaController,
                                          'text',
                                          255,
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: CustomInput()
                                              .defaultFormInputLabal('Lotação'),
                                        ),
                                        SizedBox(height: height * 0.003),
                                        CustomInput().defaultFormInput(
                                          height,
                                          width,
                                          capacityController,
                                          'number',
                                          255,
                                        ),
                                      ],
                                    ),
                    )),
                SizedBox(
                  height: height * 0.05,
                ),
                savedSuccess
                    ? savedError
                        ? SizedBox(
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
                          )
                        : SizedBox.shrink()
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
              ]))),
    );
  }

  sendTAEData() async {
    if (validadeFormFields()) {
      setState(() {
        loading = true;
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var nic = prefs.getString(PreferencesKeys.userNic);
      var agente = prefs.getString(PreferencesKeys.stmUserId);
      var data = <String, dynamic>{};
      data['provincia'] = groupValueProvinceCode;
      data['municipio'] = groupValueMunCode;
      data['user_id'] = agente;
      data['bairro'] = bairroController.text;
      data['marca'] = carBrandController.text;
      data['modelo'] = carModelController.text;
      data['numero_chassi'] = carChassiNumberController.text;
      data['matricula'] = carRegistrationController.text;
      data['contribuinte'] = nic;
      data['tell_prop'] = carOwnerContactController.text;
      data['contacto_motorista'] = carDriverContactController.text;
      data['nome_prop'] = carOwnerController.text;
      data['nome_motorista'] = carDriverController.text;
      data['lotacao'] = capacityController.text;
      data['rotas'] = rotaController.text;
      var resp = await GenericRequest().sendTransportAutomovel(data);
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
      setState(() {
        loading = false;
        savedSuccess = true;
      });
    }
  }

  bool validadeFormFields() {
    if (bairroController.text.isEmpty ||
        groupValueMunCode.isEmpty ||
        groupValueProvinceCode.isEmpty ||
        capacityController.text.isEmpty ||
        rotaController.text.isEmpty ||
        carOwnerContactController.text.isEmpty ||
        carDriverContactController.text.isEmpty ||
        carRegistrationController.text.isEmpty ||
        carModelController.text.isEmpty ||
        carBrandController.text.isEmpty ||
        carChassiNumberController.text.isEmpty ||
        carDriverController.text.isEmpty ||
        carOwnerController.text.isEmpty) {
      var snackBar =
          CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos');
      showSnackBar(snackBar);
      return false;
    } else {
      return true;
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
    print("Show municipios $jsonData");

    setState(() {
      jsonData['data']
          .forEach((item) => municipioModel.add(MunicipioModel.fromJson(item)));
      muniLoading = false;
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

  showSnackBar(snackBar) {
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
