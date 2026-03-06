import 'package:chokwe_forms/Models/fixed_store_model.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

class BancaFixaEditForm extends StatefulWidget {
  final FixedStoreModel fixedStore;
  const BancaFixaEditForm({super.key, required this.fixedStore});

  @override
  State<BancaFixaEditForm> createState() => _BancaFixaEditFormState();
}

List<String> final_market_list = [];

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
List<String> municipio_area = [
  'Inhambane',
  "Chokwe",
];

List<String> market_list_inhambane = [
  "Babalaza",
  "Barra",
  "Central",
  "Cicutituno",
  "Gilo",
  "Mafureira",
  "Mercadinho",
  "Novo",
  "Tofo",
  "Praça de estacionamento",
];

class _BancaFixaEditFormState extends State<BancaFixaEditForm> {
  TextEditingController proprietarioNameController = TextEditingController();
  TextEditingController marketNameController = TextEditingController();
  TextEditingController bancaRefController = TextEditingController();
  TextEditingController proprietarioContactController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController amountController = TextEditingController();

  bool savedSuccess = false;
  bool loading = false;
  bool isStrechedDropDown = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown3 = false;
  bool isStrechedDropDown4 = false;
  bool confimationPage = false;
  bool savedError = false;

  int? groupValue;
  int fixedStoreId = 0;

  String maketSelected = 'Selecione o mercado';

  double locationLat = 0;
  double locationLog = 0;
  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String groupValueMunCode = '';
  String groupValueProvinceCode = '';

  int? groupValue1;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    validateInitialData();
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
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      CustomInput()
                                          .defaultFormInputLabal('Província'),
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
                                                        itemCount: _list.length,
                                                        itemBuilder:
                                                            (context, index) {
                                                          return RadioListTile(
                                                              title: Text(_list
                                                                  .elementAt(
                                                                      index)),
                                                              value: index,
                                                              groupValue:
                                                                  groupValue,
                                                              onChanged: (val) {
                                                                setState(() {
                                                                  groupValue =
                                                                      val!;
                                                                  provinciTextControl =
                                                                      _list.elementAt(
                                                                          index);
                                                                  if (provinciTextControl ==
                                                                      'Inhambane') {
                                                                    groupValueProvinceCode =
                                                                        '10';
                                                                    setState(
                                                                        () {
                                                                      final_market_list =
                                                                          market_list_inhambane;
                                                                      // bairroList =
                                                                      //     Bairros()
                                                                      //         .inhambane();
                                                                      municipio_area =
                                                                          [
                                                                        'Inhambane',
                                                                      ];
                                                                      groupValueMunCode =
                                                                          '41';
                                                                      municipioTypeControllerText =
                                                                          'Inhambane';
                                                                    });
                                                                  } else {
                                                                    groupValueProvinceCode =
                                                                        '11';
                                                                    setState(
                                                                        () {
                                                                      final_market_list =
                                                                          market_list_chokwe;
                                                                      // bairroList =
                                                                      //     Bairros()
                                                                      //         .chokwe();
                                                                      municipio_area =
                                                                          [
                                                                        "Chokwe",
                                                                      ];
                                                                      municipioTypeControllerText =
                                                                          'Chokwé';
                                                                      groupValueMunCode =
                                                                          '48';
                                                                    });
                                                                  }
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
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      CustomInput()
                                          .defaultFormInputLabal('Município'),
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
                                                            municipio_area
                                                                .length,
                                                        itemBuilder:
                                                            (context, index) {
                                                          return RadioListTile(
                                                              title: Text(
                                                                  municipio_area
                                                                      .elementAt(
                                                                          index)),
                                                              value: index,
                                                              groupValue:
                                                                  groupValue1,
                                                              onChanged: (val) {
                                                                setState(() {
                                                                  groupValue1 =
                                                                      val!;
                                                                  municipioTypeControllerText =
                                                                      municipio_area
                                                                          .elementAt(
                                                                              index);
                                                                  if (municipioTypeControllerText ==
                                                                      'Inhambane') {
                                                                    groupValueMunCode =
                                                                        '41';
                                                                  } else {
                                                                    groupValueMunCode =
                                                                        '48';
                                                                  }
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
                                  // SizedBox(height: height * 0.01),
                                  CustomInput()
                                      .defaultFormInputLabal('Mercado'),
                                  SizedBox(height: height * 0.003),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isStrechedDropDown2 =
                                            !isStrechedDropDown2;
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
                                          ExpandedSection(
                                            expand: isStrechedDropDown2,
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
                                                              final_market_list
                                                                  .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return RadioListTile(
                                                                title: Text(
                                                                    final_market_list
                                                                        .elementAt(
                                                                            index)),
                                                                value: index,
                                                                groupValue:
                                                                    groupValue,
                                                                onChanged:
                                                                    (val) {
                                                                  setState(() {
                                                                    groupValue =
                                                                        val!;
                                                                    maketSelected =
                                                                        final_market_list
                                                                            .elementAt(index);
                                                                    marketNameController
                                                                            .text =
                                                                        final_market_list
                                                                            .elementAt(index);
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
      var nic = prefs.getString(PreferencesKeys.userNic);
      var agente = prefs.getString(PreferencesKeys.stmUserId);
      var formData = <String, dynamic>{};
      formData['municipio'] = groupValueMunCode;
      formData['id'] = fixedStoreId;
      formData['contruibuinte'] = nic;
      formData['referencia'] = bancaRefController.text;
      formData['mercado'] = marketNameController.text;
      formData['endereco'] = addressController.text;
      formData['valor'] = amountController.text;
      formData['latitude'] = locationLat;
      formData['longitude'] = locationLog;
      formData['agente'] = agente;

      print("Send baca fixa details $formData");
      var resp = await GenericRequest().updatedBancaFixa(formData);
      if (resp != 200) {
        setState(() {
          loading = false;
          savedSuccess = false;
          savedError = true;
        });
      } else {
        setState(() {
          loading = false;
          savedSuccess = true;
          savedError = false;
        });
        await Future.delayed(Duration(seconds: 3));
        redirectToFixedStoreList();
      }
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

  bool validadeFormFields() {
    if (marketNameController.text.isEmpty ||
        groupValueMunCode.isEmpty ||
        groupValueProvinceCode.isEmpty) {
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

  validateInitialData() {
    print("Start validate fixed store ${widget.fixedStore}");
    marketNameController.text = widget.fixedStore.mercado!;
    maketSelected = widget.fixedStore.mercado!;
    bancaRefController.text = widget.fixedStore.referencia!;
    addressController.text = widget.fixedStore.endereco!;
    setState(() {
      fixedStoreId = widget.fixedStore.id!;
    });
    if (widget.fixedStore.municipioCode == 41) {
      setState(() {
        groupValue = 1;
        provinciTextControl = 'Inhambane';
        groupValueProvinceCode = '10';
        final_market_list = market_list_inhambane;
        municipio_area = [
          'Inhambane',
        ];
        groupValueMunCode = '41';
        municipioTypeControllerText = 'Inhambane';
      });
    } else {
      setState(() {
        groupValue = 0;
        provinciTextControl = 'Gaza';
        groupValueProvinceCode = '11';
        final_market_list = market_list_chokwe;
        // bairroList =
        //     Bairros()
        //         .chokwe();
        municipio_area = [
          "Chokwe",
        ];
        municipioTypeControllerText = 'Chokwé';
        groupValueMunCode = '48';
      });
    }
  }

  redirectToFixedStoreList() {
    return Navigator.of(context)
        .pushNamedAndRemoveUntil('/fixed_store_list_page', (route) => false);
  }
}
