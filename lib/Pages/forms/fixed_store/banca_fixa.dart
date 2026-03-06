import 'dart:convert';

import 'package:chokwe_forms/Models/fixed_store_activity_type_model.dart';
import 'package:chokwe_forms/Models/marketModel.dart';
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
import 'package:chokwe_forms/components/widget/success_page.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BancaFixaForm extends StatefulWidget {
  const BancaFixaForm({super.key});

  @override
  State<BancaFixaForm> createState() => _BancaFixaFormState();
}

List<String> market_list_chokwe = [
  'Mercado Central',
  'Mercado Franice',
  'Mercado Hangane',
  'Mercado Muchopi',
  'Mercado Ntomeni',
  'Mercado Tima Tora 1',
  'Mercado Tima Tora 2',
  'Mercado Tima Tora 3',
  'Mercado Zimpeto',
  'Via Pública',
];

List<String> _list = ["Gaza", 'Inhambane'];
List<String> municipio_area = ['Inhambane', "Chokwe"];

List<String> classType = [
  "Pequeno",
  "Médio",
  "Grande",
];

List<Map<String, dynamic>> paymentType = [
  {"description":"Mensal", "code":"1"},
  {"description":"Anual", "code":"2"},
];

List<MarktsModel> final_market_list = [];

class _BancaFixaFormState extends State<BancaFixaForm> {
  TextEditingController proprietarioNameController = TextEditingController();
  TextEditingController marketNameController = TextEditingController();
  TextEditingController marketIDController = TextEditingController();
  TextEditingController bancaRefController = TextEditingController();
  TextEditingController proprietarioContactController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController classTypeController = TextEditingController();
  TextEditingController activityTypeController = TextEditingController();
  TextEditingController paymentTypeController = TextEditingController(text: "Selecione o tipo de pagamento");
  TextEditingController amountController = TextEditingController();
  TextEditingController areaController = TextEditingController(text: "");

  List<ProvinceModel> provinceList = [];
  List<FixedStoreActivityModel> activityList = [];
  List<MunicipioModel> municipioModel = [];

  bool savedSuccess = false;
  bool activityTypeLoading = false;
  bool loading = false;
  bool isStrechedDropDown = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown3 = false;
  bool isStrechedDropDown4 = false;
  bool isStrechedDropDown5 = false;
  bool isStrechedDropDown6 = false;
  bool isStrechedDropDown7 = false;
  bool confimationPage = false;
  bool assetsLoading = false;
  bool muniLoading = false;
  bool provinceLoading = false;
  bool maketLoading = false;
  int? groupValue;
  int? groupValue2;
  int? groupValue3;
  int? groupValue4;
  int? groupValue5;
  bool verifyPaymentStatusLoading = false;
  bool savedError = false;

  String maketSelected = 'Selecione o mercado';
  String classSelected = 'Selecione a classe';
  String activityTypeSelected = 'Selecione a actividade';
  String paymentTypeSelectedCode = "";

  double locationLat = 0;
  double locationLog = 0;
  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String groupValueMunCode = '';
  String groupValueProvinceCode = '';
  String activityTypeCode = '';

  int? groupValue1;

  @override
  void initState() {
    // TODO: implement initState
    getProvinceAssets();
    getMarkets();
    getActivityType();
    super.initState();

    paymentTypeController.text = paymentType[0]['description'];
    paymentTypeSelectedCode = paymentType[0]['code'];
    groupValue5 = 0;
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.matrizBancaFixa),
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
                        ? ConfirmationPageServices()
                            .success(height, "Formulário submetido com sucesso")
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
                                            "Mercado:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(maketSelected,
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
                                            "Class:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(classTypeController.text,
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
                                            "Atividade:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(activityTypeController.text,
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
                                            "Referência da Banca:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(
                                            bancaRefController.text,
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
                                            "Endereço:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(
                                            addressController.text,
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
                                            "Valor a pagar:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(
                                            amountController.text,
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
                                children: <Widget>[
                                  CustomInput().defaultFormInputLabal(
                                      maketLoading
                                          ? "Carregando Mercados"
                                          : 'Mercado'),
                                  SizedBox(height: height * 0.003),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isStrechedDropDown = false;
                                        isStrechedDropDown1 = false;
                                        // isStrechedDropDown2 = false;
                                        isStrechedDropDown3 = false;
                                        isStrechedDropDown2 =
                                            !isStrechedDropDown2;
                                        isStrechedDropDown6 = false;
                                        isStrechedDropDown5 = false;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: DefaultAppTheme.bgInputColor,
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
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
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20,
                                                          vertical: 10),
                                                      child: Text(
                                                        maketSelected,
                                                      ),
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          isStrechedDropDown1 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              false;
                                                          isStrechedDropDown3 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              !isStrechedDropDown2;
                                                          isStrechedDropDown6 =
                                                              false;
                                                          isStrechedDropDown5 =
                                                              false;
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
                                                          final_market_list
                                                              .length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RadioListTile(
                                                            title: Text(
                                                                final_market_list[
                                                                        index]
                                                                    .nomeMercado
                                                                    .toString()),
                                                            value: index,
                                                            groupValue:
                                                                groupValue2,
                                                            onChanged: (val) {
                                                              setState(() {
                                                                groupValue2 =
                                                                    val!;
                                                                maketSelected =
                                                                    final_market_list[
                                                                            index]
                                                                        .nomeMercado
                                                                        .toString();
                                                                marketNameController
                                                                    .text = final_market_list[
                                                                        index]
                                                                    .nomeMercado
                                                                    // marketIDController.text = final_market_list[ index].id
                                                                    .toString();
                                                              });
                                                            });
                                                      }),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  // CustomInput().defaultFormInput(
                                  //   height,
                                  //   width,
                                  //   marketNameController,
                                  //   'text',
                                  // ),
                                  SizedBox(height: height * 0.01),
                                  CustomInput().defaultFormInputLabal(
                                      'Referência da Banca'),
                                  SizedBox(height: height * 0.003),
                                  CustomInput().defaultFormInput(height, width,
                                      bancaRefController, 'text', 255),
                                  SizedBox(height: height * 0.01),
                                  CustomInput()
                                      .defaultFormInputLabal('Endereço'),
                                  SizedBox(height: height * 0.003),
                                  CustomInput().defaultFormInput(height, width,
                                      addressController, 'text', 255),

                                  SizedBox(height: height * 0.01),
                                  CustomInput().defaultFormInputLabal('Valor'),
                                  SizedBox(height: height * 0.003),
                                  CustomInput().defaultFormInput(height, width,
                                      amountController, 'number', 255),

                                  CustomInput().defaultFormInputLabal("Classe"),
                                  SizedBox(height: height * 0.003),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isStrechedDropDown1 = false;
                                        isStrechedDropDown2 = false;
                                        isStrechedDropDown3 = false;
                                        isStrechedDropDown2 = false;
                                        isStrechedDropDown6 = false;
                                        isStrechedDropDown5 =
                                            !isStrechedDropDown5;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: DefaultAppTheme.bgInputColor,
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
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
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20,
                                                          vertical: 10),
                                                      child: Text(
                                                        classSelected,
                                                      ),
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          isStrechedDropDown1 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              false;
                                                          isStrechedDropDown3 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              false;
                                                          isStrechedDropDown6 =
                                                              false;
                                                          isStrechedDropDown5 =
                                                              !isStrechedDropDown5;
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
                                                          classType.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RadioListTile(
                                                            title: Text(
                                                                classType[index]
                                                                    .toString()),
                                                            value: index,
                                                            groupValue:
                                                                groupValue3,
                                                            onChanged: (val) {
                                                              setState(() {
                                                                groupValue3 =
                                                                    val!;
                                                                classSelected =
                                                                    classType[
                                                                            index]
                                                                        .toString();
                                                                classTypeController
                                                                    .text = classType[
                                                                        index]
                                                                    .toString();
                                                              });
                                                            });
                                                      }),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  CustomInput().defaultFormInputLabal(
                                      activityTypeLoading
                                          ? "Carregando atividade"
                                          : "Atividade"),
                                  SizedBox(height: height * 0.003),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isStrechedDropDown = false;
                                        isStrechedDropDown1 = false;
                                        // isStrechedDropDown2 = false;
                                        isStrechedDropDown3 = false;
                                        isStrechedDropDown5 = false;
                                        isStrechedDropDown2 = false;
                                        isStrechedDropDown6 =
                                            !isStrechedDropDown6;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: DefaultAppTheme.bgInputColor,
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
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
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20,
                                                          vertical: 10),
                                                      child: Text(
                                                        activityTypeSelected,
                                                      ),
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          isStrechedDropDown1 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              false;
                                                          isStrechedDropDown3 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              false;
                                                          isStrechedDropDown5 =
                                                              false;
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
                                          ExpandedSection(
                                            expand: isStrechedDropDown6,
                                            height: 100,
                                            child: MyScrollbar(
                                              builder:
                                                  (context,
                                                          scrollController2) =>
                                                      ListView.builder(
                                                          padding:
                                                              EdgeInsets.all(0),
                                                          controller:
                                                              scrollController2,
                                                          shrinkWrap: true,
                                                          itemCount:
                                                              activityList
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(activityList[
                                                                        index]
                                                                    .nomeAtividade
                                                                    .toString()),
                                                                value: index,
                                                                groupValue:
                                                                    groupValue4,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue4 =
                                                                        val!;
                                                                    activityTypeSelected = activityList[
                                                                            index]
                                                                        .nomeAtividade
                                                                        .toString();
                                                                    activityTypeController
                                                                        .text = activityList[
                                                                            index]
                                                                        .nomeAtividade
                                                                        .toString();
                                                                    activityTypeCode =
                                                                        activityList[index]
                                                                            .id
                                                                            .toString();
                                                                  });
                                                                });
                                                          }),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: height * 0.01),
                                  CustomInput().defaultFormInputLabal("Tipo de pagamento"),
                                  SizedBox(height: height * 0.003),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isStrechedDropDown1 = false;
                                        isStrechedDropDown2 = false;
                                        isStrechedDropDown3 = false;
                                        isStrechedDropDown2 = false;
                                        isStrechedDropDown6 = false;
                                        isStrechedDropDown5 = false;
                                        isStrechedDropDown7 = !isStrechedDropDown7;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: DefaultAppTheme.bgInputColor,
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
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
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 20,
                                                          vertical: 10),
                                                      child: Text(
                                                        paymentTypeController.text,
                                                      ),
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          isStrechedDropDown1 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              false;
                                                          isStrechedDropDown3 =
                                                              false;
                                                          isStrechedDropDown2 =
                                                              false;
                                                          isStrechedDropDown6 =
                                                              false;
                                                          isStrechedDropDown5 = false;
                                                              isStrechedDropDown7 = !isStrechedDropDown7;
                                                        });
                                                      },
                                                      child: Image.asset(
                                                        isStrechedDropDown7
                                                            ? IconApp
                                                                .arrowUpCircle
                                                            : IconApp
                                                                .arrowDownCircle,
                                                        height: 20,
                                                      )),
                                                ],
                                              )),
                                          ExpandedSection(
                                            expand: isStrechedDropDown7,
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
                                                          paymentType.length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return RadioListTile(
                                                            title: Text(
                                                                paymentType[index]['description']
                                                                    .toString()),
                                                            value: index,
                                                            groupValue:
                                                                groupValue3,
                                                            onChanged: (val) {
                                                              setState(() {
                                                                groupValue5 =
                                                                    val!;
                                                                paymentTypeSelectedCode = paymentType[index]['code'].toString();
                                                                paymentTypeController.text = paymentType[index]['description'].toString();
                                                              });
                                                            });
                                                      }),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: height * 0.01),
                                  CustomInput().defaultFormInputLabal('Área'),
                                  SizedBox(height: height * 0.003),
                                  CustomInput().defaultFormInput(height, width, areaController, 'number', 255),
                                  // Row(
                                  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  //   children: [
                                  //     Expanded(
                                  //       flex: 2,
                                  //       child: Column(
                                  //         crossAxisAlignment: CrossAxisAlignment.start,
                                  //         mainAxisAlignment: MainAxisAlignment.start,
                                  //         children: [
                                  //           CustomInput().defaultFormInputLabal(
                                  //               'Nome do(a) Proprietário(a)'),
                                  //           SizedBox(height: height * 0.003),
                                  //           CustomInput().defaultFormInput(
                                  //             height,
                                  //             width,
                                  //             proprietarioNameController,
                                  //             'text',
                                  //           ),
                                  //         ],
                                  //       ),
                                  //     ),
                                  //     SizedBox(
                                  //       width: width * 0.02,
                                  //     ),
                                  //     Expanded(
                                  //       flex: 2,
                                  //       child: Column(
                                  //         crossAxisAlignment: CrossAxisAlignment.start,
                                  //         mainAxisAlignment: MainAxisAlignment.start,
                                  //         children: [
                                  //           CustomInput()
                                  //               .defaultFormInputLabal('Contacto'),
                                  //           SizedBox(height: height * 0.003),
                                  //           CustomInput().formInputWithStringPrefix(
                                  //               height,
                                  //               width,
                                  //               proprietarioContactController,
                                  //               'numeber',
                                  //               '+258 '),
                                  //         ],
                                  //       ),
                                  //     ),
                                  //   ],
                                  // ),
                                  SizedBox(height: height * 0.01),

                                  // SizedBox(height: height * 0.01),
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
          ]),
        ),
      ),
    );
  }

  sendFormData() async {
    if (validadeFormFields()) {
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
      formData['im_municipio'] = agentMunicipio;
      formData['id_contruibuinte'] = nic;
      formData['referencia'] = bancaRefController.text;
      formData['nome_mercado'] = marketNameController.text;
      formData['endereco'] = addressController.text;
      formData['class'] = classTypeController.text;
      formData['tipo_atividade'] = activityTypeCode;
      formData['amount'] = amountController.text;
      formData['latitude'] = locationLat;
      formData['longitude'] = locationLog;
      formData['agente'] = agente;
      formData['area'] = areaController.text;
      formData['payment_type'] = paymentTypeSelectedCode;
      formData['form_id'] = UUIDService().formID(formVersion!);

      print("Show dara $formData");

      print("Send baca fixa details $formData");
      // await verifyPaymentPermissionRequest(formData);
      var resp = await GenericRequest().saveBancaFixa(formData);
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

  getActivityType() async {
    setState(() {
      activityTypeLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    var data = <String, dynamic>{};
    data['municipio'] = agentMunicipio;
    var resp = await GenericRequest().getTaeActivityType(data);
    var respData = jsonDecode(resp);
    print("Activity type $respData");

    setState(() {
      respData.forEach(
          (item) => activityList.add(FixedStoreActivityModel.fromJson(item)));
      activityTypeLoading = false;
    });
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

  bool validadeFormFields() {
    if (marketNameController.text.isEmpty) {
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

  getMarkets() async {
    setState(() {
      maketLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    var data = <String, dynamic>{};
    data['municipio'] = agentMunicipio;
    var resp = await GenericRequest().getMercados(data);
    var jsonData = jsonDecode(resp);
    print("Show markts ${jsonData}");
    setState(() {
      jsonData
          .forEach((item) => final_market_list.add(MarktsModel.fromJson(item)));
      maketLoading = false;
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

  verifyPymentPermissionAlertDialog() {
    return showDialog<void>(
        context: context,
        barrierDismissible: false, // user must tap button!
        builder: (BuildContext context) =>
            StatefulBuilder(builder: (context, setState) {
              print("Verify payment permission the request ");
              // if (controlVerifyRequest ==
              //     0) {
              //   print(
              //       "Getting the request $controlVerifyRequest");
              //   verifyDocStatus(
              //       landSolicitationList[
              //               index]
              //           .id
              //           .toString(),
              //       setState);
              // }
              return AlertDialog(
                title: Center(
                  child: Text(
                    'Verificando o estado de Pagamento',
                    style:
                        DefaultAppTheme().descriptionSizedTextStyleBlack(17.0),
                    textAlign: TextAlign.center,
                  ),
                ),
                content: verifyPaymentStatusLoading
                    ? SizedBox(
                        height: 50,
                        child: Center(
                          child: LoadingIndicator.simpleLoading(
                              color: DefaultAppTheme.iconFieldIconColor),
                        ),
                      )
                    : const SizedBox.shrink(),
                // actions: <Widget>[
                //   verifyDocStatusLoading
                //       ? const SizedBox
                //           .shrink()
                //       : TextButton(
                //           child: Text(
                //             showForm
                //                 ? "Formulário"
                //                 : "Fechar",
                //             style: DefaultAppTheme()
                //                 .sucessDescriptionSizedTextStyle(
                //                     15.0),
                //           ),
                //           onPressed:
                //               () {
                //             if (showForm) {
                //               print(
                //                   "Redirect");
                //               Navigator.of(context).pushNamed(
                //                   '/terreno_form_maputo',
                //                   arguments: landSolicitationList[index]
                //                       .id
                //                       .toString());
                //             } else {
                //               Navigator.of(
                //                       context)
                //                   .pop();
                //             }
                //           },
                //         ),
                // ],
              );
            }));
  }

  verifyPaymentPermissionRequest(formData) async {
    setState(() {
      verifyPaymentStatusLoading = true;
    });
    verifyPymentPermissionAlertDialog();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    var data = <String, dynamic>{};
    data['municipioID'] = agentMunicipio;
    var resp = await GenericRequest().verifyPaymentPermission(data);
    var jsonData = jsonDecode(resp);
    print("My permission ${jsonData}");
    if (jsonData['payment_permission']) {
      Navigator.of(context).pop();
      setState(() {
        verifyPaymentStatusLoading = false;
      });
      // Redirect to payment area
    } else {
      // Send data to server
      Navigator.of(context).pop();
      var resp = await GenericRequest().saveBancaFixa(formData);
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
}
