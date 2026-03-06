import 'dart:async';
import 'dart:convert';

import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/finalidade.dart';
import 'package:chokwe_forms/Models/immobile_model.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Services/constants/bairros.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/requests/nic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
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
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditMatrizPredialPage extends StatefulWidget {
  final ImmobileModel immobile;
  const EditMatrizPredialPage({
    super.key,
    required this.immobile,
  });

  @override
  State<EditMatrizPredialPage> createState() => _EditMatrizPredialPageState();
}

List<String> _list = ["Gaza", 'Inhambane', 'Manica'];
List<String> municipio_area = ['Inhambane', "Chókwè", "Chimoio"];

List<String> _purpose_roperty = [
  'Habitacional',
  "Comercial, Industrial, Prest. Serviços",
  "Misto",
  "S/Fins Lucrativas",
];

List<String> _landRegistryOffice = [
  'Livros',
  "Folhas",
];

const List<Widget> getValueType = <Widget>[
  Text('Calculado'),
  Text('Estipulado'),
];

final List<bool> _selectedTypeStipulatedValue = <bool>[true, false];

class _EditMatrizPredialPageState extends State<EditMatrizPredialPage> {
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
  TextEditingController activityValueTypeControler = TextEditingController();

  List<FinalidadeModel> finalidadeList = [];
  List<MunicipioModel> municipioModel = [];
  List<BairroModel> bairroModel = [];
  List<ProvinceModel> provinceList = [];

  List<String> bairroList = Bairros().chokwe();
  bool isStrechedDropDown = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown3 = false;
  bool isStrechedDropDown4 = false;
  bool savedSuccess = false;
  bool loading = false;
  bool confimationPage = false;
  bool assetsLoading = false;
  bool bairroLoading = false;
  bool muniLoading = false;
  bool isCalculatedTypeStipulatedValue = false;
  bool vertical = false;
  bool provinceLoading = false;

  int? groupValue;
  int? groupValue1;
  int? groupValue2;
  int? groupValue3;

  double locationLat = 0;
  double locationLog = 0;
  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String bairroTextControl = 'Selecione o bairro';
  String purposeRopertyControllerText = 'Habitacional';
  // String strDateControlerText = '';
  String groupValueMunCode = '';
  String groupValueProvinceCode = '';
  String sucessDescriptionText = '';
  String stringTypeStipulatedID = '0';
  String stringTypeStipulatedValue = 'Calculado';

  int _start = 3;
  final oneSec = const Duration(seconds: 1);
  Timer? _timer;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getProvinceAssets();
    validateInitialData();
    getAssets();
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
                child: savedSuccess
                    ? Column(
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
                            "Formulário submetido com sucesso, será redirecionado automaticamente para a lista de Imóveis em alguns segundos",
                            textAlign: TextAlign.center,
                            style: DefaultAppTheme()
                                .descriptionSizedTextStyle(14.0),
                          )
                        ],
                      )
                    : confimationPage
                        ? AnimatedOpacity(
                            opacity: confimationPage ? 1.0 : 0.0,
                            duration: const Duration(seconds: 1),
                            child: Padding(
                              padding:
                                  EdgeInsets.only(left: 10, right: 10, top: 10),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text("Confirme os dados",
                                          style: DefaultAppTheme()
                                              .formInputTextSizedStyle(18.0)),
                                      SizedBox(
                                        width: width * 0.03,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          loading
                                              ? const SizedBox()
                                              : setState(() {
                                                  animatedHeight = 0;
                                                  animatedHeightForm = 0.8;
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
                                        "Província:",
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        municipioTypeControllerText,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        bairroTextControl,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                        "Finalidade:",
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        purposeRopertyControllerText,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                        "Área do Talhão:",
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        area_do_talhaoController.text,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                        "Área Construída:",
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        areaConstruidaController.text,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                        "Ano de construção:",
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        strDateControlerText.text,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        stringTypeStipulatedValue,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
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
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Valor da actividade",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                              activityValueTypeControler.text,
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
                        : AnimatedOpacity(
                            opacity: confimationPage ? 0.0 : 1.0,
                            duration: const Duration(seconds: 900),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: <Widget>[
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    CustomInput().defaultFormInputLabal(
                                        provinceLoading
                                            ? 'Carregando província'
                                            : 'Província'),
                                    SizedBox(height: height * 0.003),
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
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
                                                isStrechedDropDown =
                                                    !isStrechedDropDown;
                                              });
                                            },
                                            child: Container(
                                                height: height * 0.060,
                                                width: double.infinity,
                                                padding:
                                                    EdgeInsets.only(right: 10),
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
                                                                horizontal: 20,
                                                                vertical: 10),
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
                                                          provinceList.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RadioListTile(
                                                            title: Text(
                                                                provinceList[
                                                                        index]
                                                                    .description
                                                                    .toString()),
                                                            value: index,
                                                            groupValue:
                                                                groupValue,
                                                            onChanged: (val) {
                                                              setState(() {
                                                                groupValue =
                                                                    val!;
                                                                provinciTextControl =
                                                                    provinceList[
                                                                            index]
                                                                        .description
                                                                        .toString();
                                                                groupValueProvinceCode =
                                                                    provinceList[
                                                                            index]
                                                                        .code
                                                                        .toString();

                                                                // if (provinciTextControl ==
                                                                //     'Inhambane') {
                                                                //   setState(() {
                                                                //     groupValueProvinceCode =
                                                                //         '10';
                                                                //   });
                                                                //   // setState(() {
                                                                //   //   bairroList =
                                                                //   //       Bairros()
                                                                //   //           .inhambane();
                                                                //   //   municipio_area =
                                                                //   //       [
                                                                //   //     'Inhambane',
                                                                //   //   ];
                                                                //   //   // groupValueMunCode =
                                                                //   //   //     '41';
                                                                //   //   // municipioTypeControllerText =
                                                                //   //   //     'Inhambane';
                                                                //   // });
                                                                // } else if (provinciTextControl ==
                                                                //     'Manica') {
                                                                //   // bairroList =
                                                                //   //     Bairros()
                                                                //   //         .chimoio();
                                                                //   // municipio_area =
                                                                //   //     [
                                                                //   //   'Chimoio',
                                                                //   // ];
                                                                //   setState(() {
                                                                //     groupValueMunCode =
                                                                //         '1';
                                                                //     groupValueProvinceCode =
                                                                //         '1';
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
                                                                //     groupValueMunCode =
                                                                //         '11';
                                                                //     groupValueProvinceCode =
                                                                //         '11';
                                                                //   });
                                                                // }
                                                                setState(() {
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    CustomInput().defaultFormInputLabal(
                                        muniLoading
                                            ? 'Carregando município'
                                            : 'Município'),
                                    SizedBox(height: height * 0.003),
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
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
                                                isStrechedDropDown1 =
                                                    !isStrechedDropDown1;
                                              });
                                            },
                                            child: Container(
                                                height: height * 0.060,
                                                width: double.infinity,
                                                padding:
                                                    EdgeInsets.only(right: 10),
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
                                                                horizontal: 20,
                                                                vertical: 10),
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
                                                          municipioModel.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RadioListTile(
                                                            title: Text(
                                                                municipioModel[
                                                                        index]
                                                                    .nomeMunicipio
                                                                    .toString()),
                                                            value: index,
                                                            groupValue:
                                                                groupValue1,
                                                            onChanged: (val) {
                                                              setState(() {
                                                                groupValue1 =
                                                                    val!;
                                                                municipioTypeControllerText =
                                                                    municipioModel[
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
                                                                groupValueMunCode =
                                                                    municipioModel[
                                                                            index]
                                                                        .idMunicipio
                                                                        .toString();
                                                                getBairros(
                                                                    municipioModel[
                                                                            index]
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    CustomInput().defaultFormInputLabal(
                                        bairroLoading
                                            ? 'Carregando bairos'
                                            : 'Bairro'),
                                    SizedBox(height: height * 0.003),
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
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
                                                isStrechedDropDown3 =
                                                    !isStrechedDropDown3;
                                              });
                                            },
                                            child: Container(
                                                height: height * 0.060,
                                                width: double.infinity,
                                                padding:
                                                    EdgeInsets.only(right: 10),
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
                                                                horizontal: 20,
                                                                vertical: 10),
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
                                                      itemCount:
                                                          bairroModel.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RadioListTile(
                                                            title: Text(
                                                                bairroModel[
                                                                        index]
                                                                    .nomeBairro
                                                                    .toString()),
                                                            value: index,
                                                            groupValue:
                                                                groupValue3,
                                                            onChanged: (val) {
                                                              setState(() {
                                                                groupValue3 =
                                                                    val!;
                                                                bairroTextControl =
                                                                    bairroModel[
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
                                // CustomInput().defaultFormInputLabal('Bairro'),
                                // SizedBox(height: height * 0.003),
                                // CustomInput().defaultFormInput(
                                //   height,
                                //   width,
                                //   bairroController,
                                //   'text',
                                // ),
                                SizedBox(height: height * 0.01),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    CustomInput().defaultFormInputLabal(
                                        assetsLoading
                                            ? "Carrengando dados..."
                                            : 'Finalidade'),
                                    SizedBox(height: height * 0.003),
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: DefaultAppTheme.bgInputColor,
                                      ),
                                      child: Column(
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                isStrechedDropDown1 = false;
                                                isStrechedDropDown = false;
                                                isStrechedDropDown3 = false;
                                                isStrechedDropDown2 =
                                                    !isStrechedDropDown2;
                                              });
                                            },
                                            child: Container(
                                                height: height * 0.060,
                                                width: double.infinity,
                                                padding:
                                                    EdgeInsets.only(right: 10),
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
                                                                horizontal: 20,
                                                                vertical: 10),
                                                        child: Text(
                                                          purposeRopertyControllerText,
                                                        ),
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                        onTap: () {
                                                          setState(() {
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
                                                          finalidadeList.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RadioListTile(
                                                            title: Text(
                                                                finalidadeList[
                                                                        index]
                                                                    .description
                                                                    .toString()),
                                                            value: index,
                                                            groupValue:
                                                                groupValue2,
                                                            onChanged: (val) {
                                                              setState(() {
                                                                groupValue2 =
                                                                    val!;
                                                                purposeRopertyControllerText =
                                                                    finalidadeList[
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
                                SizedBox(height: height * 0.01),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          CustomInput().defaultFormInputLabal(
                                              'Área do Talhão'),
                                          SizedBox(height: height * 0.003),
                                          CustomInput().defaultFormInput(
                                            height,
                                            width,
                                            area_do_talhaoController,
                                            'number',
                                            255,
                                          )
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: width * 0.02,
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          CustomInput().defaultFormInputLabal(
                                              'Área Construída'),
                                          SizedBox(height: height * 0.003),
                                          CustomInput().defaultFormInput(
                                              height,
                                              width,
                                              areaConstruidaController,
                                              'number',
                                              255)
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: height * 0.01),
                                CustomInput()
                                    .defaultFormInputLabal('Ano de construção'),
                                SizedBox(height: height * 0.003),
                                CustomInput().defaultFormInput(height, width,
                                    strDateControlerText, 'number', 4),
                                // CustomInput().defaultFormDatePiker(
                                //     context,
                                //     height,
                                //     width,
                                //     immobileDateController,
                                //     strDateControlerText,
                                //     setState),
                                SizedBox(height: height * 0.01),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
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
                                            for (int i = 0;
                                                i <
                                                    _selectedTypeStipulatedValue
                                                        .length;
                                                i++) {
                                              // if(i == index){
                                              //   print("Verify selected fiedl ${getValueType[i]}")
                                              // }

                                              _selectedTypeStipulatedValue[i] =
                                                  i == index;
                                            }
                                          });
                                        },
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(8)),
                                        selectedBorderColor:
                                            DefaultAppTheme.baseColor,
                                        selectedColor: Colors.white,
                                        fillColor: DefaultAppTheme.baseColor,
                                        color: DefaultAppTheme.titleTextColor,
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
                                          CustomInput().defaultFormInputLabal(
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
                                confimationPage ? "Confirmo" : "Submeter",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                      ),
                      onPressed: () {
                        if (validateFormFields()) {
                          loading
                              ? SizedBox.shrink()
                              : confimationPage
                                  ? sendFormData()
                                  : setState(() {
                                      confimationPage = true;
                                      animatedHeight = 0.5;
                                      animatedHeightForm = 0;
                                    });
                        }
                      },
                    ),
                  ),
          ]),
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
    var nic = prefs.getString(PreferencesKeys.userNic);
    var agente = prefs.getString(PreferencesKeys.stmUserId);
    var formData = <String, dynamic>{};
    formData['provincia'] = groupValueProvinceCode;
    formData['municipio'] = groupValueMunCode;
    formData['bairro'] = bairroController.text;
    formData['area_talhao'] = area_do_talhaoController.text;
    formData['area_construida'] = areaConstruidaController.text;
    formData['ano_construcao'] = strDateControlerText.text;
    formData['contribuinte'] = widget.immobile.contribuente;
    formData['finalidade'] = purposeRopertyControllerText;
    formData['tipo'] = '';
    formData['latitude'] = locationLat;
    formData['longitude'] = locationLog;
    formData['id'] = widget.immobile.nir;
    formData['agente'] = agente;
    formData['tipo_vp'] = stringTypeStipulatedValue;
    formData['valor_estipulado'] = activityValueTypeControler.text;

    var resp = await GenericRequest().updateMatrizPredial(formData);

    if (resp == 200) {
      setState(() {
        savedSuccess = true;
        sucessDescriptionText =
            'Será redirecionado automaticamente para a lista de Imóveis em';
        loading = false;
      });
    } else {
      setState(() {
        savedSuccess = false;
        sucessDescriptionText =
            'Será redirecionado automaticamente para a lista de Imóveis em';
        loading = false;
      });
    }
    await Future.delayed(Duration(seconds: 3));
    redirectToImmobileList();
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

  validateFormFields() {
    if (groupValueProvinceCode.isEmpty ||
        groupValueProvinceCode.isEmpty ||
        groupValueMunCode.isEmpty ||
        bairroController.text.isEmpty ||
        area_do_talhaoController.text.isEmpty ||
        areaConstruidaController.text.isEmpty ||
        strDateControlerText.text.isEmpty ||
        purposeRopertyControllerText.isEmpty) {
      var snackBar =
          CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos');
      showSnackBar(snackBar);
      return false;
    } else {
      var dateTime = new DateTime.now();
      if (int.parse(strDateControlerText.text) > dateTime.year ||
          int.parse(strDateControlerText.text) < 1970) {
        var snackBar =
            CustomSnackBar().errorSnackBar('Por favor, insira uma data valida');
        showSnackBar(snackBar);
        return false;
      } else {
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
  }

  showSnackBar(snackBar) {
    // widget.snakBarKey.currentState!.showSnackBar(snackBar);
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  validateInitialData() {
    if (widget.immobile.imProvincia.toString() == '10') {
      setState(() {
        groupValue = 1;
        provinciTextControl = 'Inhambane';
        bairroList = Bairros().inhambane();
      });
    } else {
      setState(() {
        groupValue = 0;
        provinciTextControl = 'Gaza';
        bairroList = Bairros().chokwe();
      });
    }

    if (widget.immobile.imProvincia.toString() == '1') {
      setState(() {
        groupValue = 1;
        provinciTextControl = 'Manica';
        bairroList = Bairros().inhambane();
      });
    }
    if (widget.immobile.imMunicipio.toString() == '41') {
      setState(() {
        groupValue1 = 0;
        municipioTypeControllerText = 'Inhambane';
      });
    } else {
      groupValue1 = 1;
      municipioTypeControllerText = 'Chókwè';
    }

    if (widget.immobile.imMunicipio.toString() == '18') {
      setState(() {
        groupValue1 = 0;
        municipioTypeControllerText = 'Chimoio';
      });
    }
    if (widget.immobile.dataConstrucao!.isNotEmpty) {
      if (widget.immobile.dataConstrucao!.length > 4) {
        var date = DateFormat("yyyy-MM-dd")
            .parse(widget.immobile.dataConstrucao.toString());
        strDateControlerText.text = DateFormat('yyyy').format(date);
        immobileDateController.text = DateFormat('yyyy').format(date);
      } else {
        strDateControlerText.text = widget.immobile.dataConstrucao!;
        immobileDateController.text = widget.immobile.dataConstrucao!;
      }
    }
    print("The value is estipulated ${widget.immobile.tipo_vp}");
    if (widget.immobile.tipo_vp == 'Estipulado') {
      print("The value is estipulated ${widget.immobile.tipo_vp}");
      setState(() {
        activityValueTypeControler.text = widget.immobile.valor!;
        stringTypeStipulatedValue = 'Estipulado';
        _selectedTypeStipulatedValue[1] = true;
        _selectedTypeStipulatedValue[0] = false;
        isCalculatedTypeStipulatedValue = true;
      });
    }

    setState(() {
      groupValueMunCode = widget.immobile.imMunicipio.toString();
      groupValueProvinceCode = widget.immobile.imProvincia.toString();
      bairroController.text = widget.immobile.imBairro.toString();
      bairroTextControl = widget.immobile.imBairro.toString();
      area_do_talhaoController.text = widget.immobile.areaTalhao.toString();
      areaConstruidaController.text = widget.immobile.areaConstruida.toString();
      purposeRopertyControllerText = widget.immobile.finalidade.toString();
    });

    getMunicipio(widget.immobile.imProvincia.toString());
    getBairros(widget.immobile.imMunicipio.toString(), isUpadate: false);
  }

  redirectToImmobileList() {
    return Navigator.of(context)
        .pushNamedAndRemoveUntil('/immobile_list_page', (route) => false);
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

  getBairros(municipio, {isUpadate = true}) async {
    setState(() {
      if (isUpadate) {
        bairroTextControl = 'Selecione o bairro';
      }
      bairroLoading = true;
    });
    var data = <String, dynamic>{};
    data['municipio'] = municipio;
    var resp = await GenericRequest().getBairro(data);
    var jsonData = jsonDecode(resp);

    if (jsonData.containsKey('data')) {
      print("Shoe resp $resp");

      print("Show result bairos ${jsonData['data'][1]}");
      setState(() {
        jsonData['data']
            .forEach((item) => bairroModel.add(BairroModel.fromJson(item)));
        bairroLoading = false;
      });
    } else {
      var snackBar = CustomSnackBar().errorSnackBar(jsonData['message']);
      showSnackBar(snackBar);
      print("Show Error message ");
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
