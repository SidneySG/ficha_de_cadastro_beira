import 'dart:async';
import 'dart:convert';

import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Services/constants/bairros.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/auth.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/requests/nic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/dropDown/expanded_section.dart';
import 'package:chokwe_forms/components/widget/dropDown/scroll_bar.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NicValidationPage extends StatefulWidget {
  BuildContext builderContext;
  String routeName;
  bool isImmobileValidate;
  bool isFixedStoreValidate;
  bool directRedirection;
  bool isLandForm;
  NicValidationPage(
      {super.key,
      required this.builderContext,
      required this.routeName,
      required this.isImmobileValidate,
      required this.isFixedStoreValidate,
      required this.directRedirection,
      required this.isLandForm});

  @override
  State<NicValidationPage> createState() => _NicValidationPageState();
}

List<String> municipios = ['Inhambane', "Chokwe", "Chimoio"];
List<String> bairro = ['Inhambane', "Chokwe", "Chimoio"];
List<String> _list = ["Gaza", 'Inhambane', "Manica"];

List<BairroModel> bairroModel = [];

class _NicValidationPageState extends State<NicValidationPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  TextEditingController memberNicController = TextEditingController();
  TextEditingController firstNameNicController = TextEditingController();
  TextEditingController companyNameNicController = TextEditingController();
  TextEditingController lastNameNicController = TextEditingController();
  TextEditingController phoneNumberNicController = TextEditingController();
  TextEditingController bairroController = TextEditingController();
  final List<bool> _selectedAccountType = <bool>[true, false];

  List<Widget> getValueType = <Widget>[
    const Text('Normal'),
    const Text('Jurídico'),
  ];

  List<String> bairroList = [];
  List<MunicipioModel> municipioModel = [];
  List<ProvinceModel> provinceList = [];

  String municipioTypeControllerText = 'Selecione o município';
  String stringAccountTypeText = '';
  String bairroTextControl = 'Selecione o bairro';
  String provinciTextControl = 'Selecione a província';
  String groupValueProvinceCode = '';

  AnimationController? expandController;
  Animation<double>? animation;
  bool nicRegistrationControl = false;
  bool isLegalAccount = false;
  bool nicSuccess = false;
  bool nicValid = false;
  bool loading = false;
  bool visible = true;
  bool showNicDetails = false;
  bool showNicValidatedDetails = false;
  bool reduceAnimatedSize = false;
  bool animatedResgistrationSize = false;
  bool validateOtp = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown3 = false;
  bool isStrechedDropDown = false;
  bool isStrechedDropDown2 = false;
  bool muniLoading = false;
  bool bairroLoading = false;
  bool provinceLoading = false;
  Timer? _timer;

  double animatedHeight = 0;
  double animatedWidth = 0.6;

  String errorDescription = '';
  String nicDescription = '';
  String otpCodeText = '';
  String groupValueMunCode = '';

  int foundimovelText = 0;
  int foundFixedStoreCount = 0;

  int? groupValue1;
  int? groupValue;
  int? groupValue3;

  @override
  initState() {
    getProvinceAssets();
    super.initState();
  }

  // @override
  // void dispose() {
  //   expandController!.dispose();
  //   super.dispose();
  // }
  @override
  void dispose() {
    if (_timer != null) _timer!.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: SingleChildScrollView(
        child: Container(
            decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(11.0),
                    topRight: Radius.circular(11.0))),
            child: SingleChildScrollView(
              child: AnimatedContainer(
                duration: const Duration(seconds: 1),
                curve: Curves.fastOutSlowIn,
                padding: EdgeInsets.only(top: 2, left: 5, right: 5),
                height: animatedResgistrationSize
                    ? height * 0.93
                    : reduceAnimatedSize
                        ? height * 0.48
                        : height * 0.54,
                width: width * 1,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      nicSuccess
                          ? SizedBox.shrink()
                          : Align(
                              alignment: Alignment.topRight,
                              child: SizedBox(
                                width: width * 0.35,
                                child: ElevatedButton.icon(
                                  icon: const SizedBox.shrink(),
                                  style:
                                      DefaultAppTheme().customButtonFormStyle(),
                                  label: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Text(
                                      nicRegistrationControl
                                          ? "Verificar"
                                          : "Cadastrar",
                                      style: TextStyle(
                                          color: DefaultAppTheme
                                              .iconFieldIconColor,
                                          fontSize: 12),
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      animatedResgistrationSize =
                                          !animatedResgistrationSize;
                                      if (nicRegistrationControl) {
                                        nicRegistrationControl =
                                            (nicRegistrationControl == false);
                                      } else {
                                        Future.delayed(
                                            Duration(milliseconds: 700), () {
                                          // <-- Delay here

                                          setState(() {
                                            nicRegistrationControl =
                                                (nicRegistrationControl ==
                                                    false); // <-- Code run after delay
                                          });
                                        });
                                      }
                                    });
                                  },
                                ),
                              ),
                            ),

                      Padding(
                        padding: EdgeInsets.only(left: 32, right: 32),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              SizedBox(
                                height: height * 0.008,
                              ),
                              Center(
                                child: Image.asset(
                                  'lib/components/assets/icons/registration_icon.png',
                                  height: height * 0.13,
                                ),
                              ),
                              SizedBox(
                                height: height * 0.02,
                              ),
                              Center(
                                child: Text(
                                  "Verificação",
                                  style: DefaultAppTheme()
                                      .formInputTextSizedStyle(25.0),
                                ),
                              ),
                              animatedResgistrationSize
                                  ? SizedBox(
                                      height: height * 0.004,
                                    )
                                  : SizedBox(
                                      height: height * 0.008,
                                    ),
                              animatedResgistrationSize
                                  ? const SizedBox()
                                  : Center(
                                      child: Text(
                                        "Para preenchimento do formulário será necessário",
                                        style: DefaultAppTheme()
                                            .descriptionSizedTextStyle(11.0),
                                      ),
                                    ),
                              animatedResgistrationSize
                                  ? const SizedBox()
                                  : Center(
                                      child: Text(
                                        "verificar o Número de Identificação",
                                        style: DefaultAppTheme()
                                            .descriptionSizedTextStyle(11.0),
                                      ),
                                    ),
                              animatedResgistrationSize
                                  ? const SizedBox()
                                  : Center(
                                      child: Text(
                                        "Cadastral (NIC) do munícipe.",
                                        style: DefaultAppTheme()
                                            .descriptionSizedTextStyle(11.0),
                                      ),
                                    ),

                              SizedBox(
                                height: height * 0.02,
                              ),
                              // Container(
                              //   height: height * 0.04,
                              //   width: width * 0.6,
                              //   decoration: const BoxDecoration(
                              //       borderRadius:
                              //           BorderRadius.all(Radius.circular(5)),
                              //       color: Colors.redAccent),
                              //   child: Center(child: Text("Error text here")),
                              // ),
                              AnimatedContainer(
                                // Use the properties stored in the State class.
                                width: width * animatedWidth,
                                height: height * animatedHeight,
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(5)),
                                    color: Colors.transparent),
                                // Define how long the animation should take.
                                duration: const Duration(seconds: 1),
                                // Provide an optional curve to make the animation feel smoother.
                                curve: Curves.fastOutSlowIn,
                                child: Center(
                                    child: Text(
                                  errorDescription,
                                  style: nicSuccess
                                      ? DefaultAppTheme()
                                          .sucessDescriptionSizedTextStyle(12.0)
                                      : DefaultAppTheme()
                                          .errorDescriptionSizedTextStyle(12.0),
                                  textAlign: TextAlign.center,
                                )),
                              ),
                              SizedBox(
                                height: height * 0.01,
                              ),
                              showNicDetails
                                  ? AnimatedOpacity(
                                      opacity: visible ? 0.0 : 1.0,
                                      duration:
                                          const Duration(milliseconds: 500),
                                      child: SizedBox(
                                        height: height * 0.52,
                                        child: SingleChildScrollView(
                                          child: Column(children: [
                                            Container(
                                              height: height * 0.05,
                                              decoration: DefaultAppTheme()
                                                  .formContainerStyle(),
                                              child: Center(
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      nicDescription,
                                                      style: DefaultAppTheme()
                                                          .formTitleTextStyle(),
                                                    ),
                                                    SizedBox(
                                                      width: width * 0.02,
                                                    ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        Clipboard.setData(
                                                          ClipboardData(
                                                            text:
                                                                nicDescription,
                                                          ),
                                                        );
                                                      },
                                                      child: Icon(
                                                        Ionicons.copy,
                                                        size: 20,
                                                        color: DefaultAppTheme
                                                            .iconFieldIconColor,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ]),
                                        ),
                                      ),
                                    )
                                  : nicRegistrationControl
                                      ? SingleChildScrollView(
                                          child: AnimatedOpacity(
                                            // If the widget is visible, animate to 0.0 (invisible).
                                            // If the widget is hidden, animate to 1.0 (fully visible).

                                            opacity: visible ? 1.0 : 0.0,
                                            duration: const Duration(
                                                milliseconds: 500),
                                            // The green box must be a child of the AnimatedOpacity widget.
                                            child: SizedBox(
                                              height: height * 0.52,
                                              child: SingleChildScrollView(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          CustomInput()
                                                              .defaultFormInputLabal(
                                                                  'Contribuinte'),
                                                          SizedBox(
                                                              height: height *
                                                                  0.003),
                                                          ToggleButtons(
                                                            direction:
                                                                Axis.horizontal,
                                                            onPressed:
                                                                (int index) {
                                                              setState(() {
                                                                isLegalAccount =
                                                                    index == 0
                                                                        ? false
                                                                        : true;

                                                                // Tipo de conta
                                                                // 1 == Normal
                                                                // 2 == Juridica
                                                                stringAccountTypeText =
                                                                    index == 0
                                                                        ? '1'
                                                                        : '2';

                                                                print(
                                                                    "Verify selected fiedl ${index}");
                                                                for (int i = 0;
                                                                    i <
                                                                        _selectedAccountType
                                                                            .length;
                                                                    i++) {
                                                                  // if(i == index){
                                                                  //   print("Verify selected fiedl ${getValueType[i]}")
                                                                  // }

                                                                  _selectedAccountType[
                                                                          i] =
                                                                      i ==
                                                                          index;
                                                                }
                                                              });
                                                            },
                                                            borderRadius:
                                                                const BorderRadius
                                                                    .all(Radius
                                                                        .circular(
                                                                            8)),
                                                            selectedBorderColor:
                                                                DefaultAppTheme
                                                                    .baseColor,
                                                            selectedColor:
                                                                Colors.white,
                                                            fillColor:
                                                                DefaultAppTheme
                                                                    .baseColor,
                                                            color: DefaultAppTheme
                                                                .titleTextColor,
                                                            constraints:
                                                                const BoxConstraints(
                                                              minHeight: 40.0,
                                                              minWidth: 80.0,
                                                            ),
                                                            isSelected:
                                                                _selectedAccountType,
                                                            children:
                                                                getValueType,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        height: height * 0.01),
                                                    isLegalAccount
                                                        ? Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            children: [
                                                              CustomInput()
                                                                  .defaultFormInputLabal(
                                                                      'Nome da empresa'),
                                                              SizedBox(
                                                                  height:
                                                                      height *
                                                                          0.003),
                                                              CustomInput()
                                                                  .formInputPrefixIcon(
                                                                      height,
                                                                      width,
                                                                      companyNameNicController,
                                                                      Ionicons
                                                                          .person,
                                                                      'text',
                                                                      ''),
                                                            ],
                                                          )
                                                        : const SizedBox
                                                            .shrink(),
                                                    SizedBox(
                                                        height: height * 0.01),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                          flex: 2,
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            children: [
                                                              CustomInput().defaultFormInputLabal(
                                                                  isLegalAccount
                                                                      ? 'Nome do proprietário'
                                                                      : 'Primeiro Nome'),
                                                              SizedBox(
                                                                  height:
                                                                      height *
                                                                          0.003),
                                                              CustomInput()
                                                                  .formInputPrefixIcon(
                                                                      height,
                                                                      width,
                                                                      firstNameNicController,
                                                                      Ionicons
                                                                          .person,
                                                                      'text',
                                                                      ''),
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
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            children: [
                                                              CustomInput().defaultFormInputLabal(
                                                                  isLegalAccount
                                                                      ? 'Apelido do proprietário'
                                                                      : 'Apelido'),
                                                              SizedBox(
                                                                  height:
                                                                      height *
                                                                          0.003),
                                                              CustomInput()
                                                                  .formInputPrefixIcon(
                                                                      height,
                                                                      width,
                                                                      lastNameNicController,
                                                                      Ionicons
                                                                          .person,
                                                                      'text',
                                                                      ''),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                        height: height * 0.01),
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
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
                                                                    .circular(
                                                                        10),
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
                                                                    height: height * 0.060,
                                                                    width: double.infinity,
                                                                    padding: EdgeInsets.only(right: 10),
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
                                                                            padding:
                                                                                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                                                                              isStrechedDropDown ? IconApp.arrowUpCircle : IconApp.arrowDownCircle,
                                                                              height: 20,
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
                                                                          padding: EdgeInsets.all(
                                                                              0),
                                                                          controller:
                                                                              scrollController2,
                                                                          shrinkWrap:
                                                                              true,
                                                                          itemCount: provinceList
                                                                              .length,
                                                                          itemBuilder:
                                                                              (context, index) {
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
                                                                                    //   setState(() {
                                                                                    //     groupValueProvinceCode = '1';
                                                                                    //   });
                                                                                    // } else {
                                                                                    //   setState(() {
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
                                                      ],
                                                    ),
                                                    SizedBox(
                                                        height: height * 0.01),
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        CustomInput()
                                                            .defaultFormInputLabal(
                                                                muniLoading
                                                                    ? 'Carregando município'
                                                                    : 'Município'),
                                                        SizedBox(
                                                            height:
                                                                height * 0.003),
                                                        Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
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
                                                                    height: height * 0.060,
                                                                    width: double.infinity,
                                                                    padding: EdgeInsets.only(right: 10),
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
                                                                            padding:
                                                                                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                                                            child:
                                                                                Text(
                                                                              municipioTypeControllerText,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        GestureDetector(
                                                                            onTap:
                                                                                () {
                                                                              setState(() {
                                                                                isStrechedDropDown1 = !isStrechedDropDown1;
                                                                              });
                                                                            },
                                                                            child:
                                                                                Image.asset(
                                                                              isStrechedDropDown1 ? IconApp.arrowUpCircle : IconApp.arrowDownCircle,
                                                                              height: 20,
                                                                            )),
                                                                      ],
                                                                    )),
                                                              ),
                                                              ExpandedSection(
                                                                expand:
                                                                    isStrechedDropDown1,
                                                                height: 100,
                                                                child:
                                                                    MyScrollbar(
                                                                  builder: (context, scrollController2) => ListView
                                                                      .builder(
                                                                          padding: EdgeInsets.all(
                                                                              0),
                                                                          controller:
                                                                              scrollController2,
                                                                          shrinkWrap:
                                                                              true,
                                                                          itemCount: municipioModel
                                                                              .length,
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            return RadioListTile(
                                                                                title: Text(municipioModel[index].nomeMunicipio.toString()),
                                                                                value: index,
                                                                                groupValue: groupValue1,
                                                                                onChanged: (val) {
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
                                                    SizedBox(
                                                        height: height * 0.01),
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        CustomInput()
                                                            .defaultFormInputLabal(
                                                                bairroLoading
                                                                    ? 'Carregando bairos'
                                                                    : 'Bairro'),
                                                        SizedBox(
                                                            height:
                                                                height * 0.003),
                                                        Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10),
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
                                                                    height: height * 0.060,
                                                                    width: double.infinity,
                                                                    padding: EdgeInsets.only(right: 10),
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
                                                                            padding:
                                                                                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                                                            child:
                                                                                Text(
                                                                              bairroTextControl,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        GestureDetector(
                                                                            onTap:
                                                                                () {
                                                                              setState(() {
                                                                                isStrechedDropDown3 = !isStrechedDropDown3;
                                                                              });
                                                                            },
                                                                            child:
                                                                                Image.asset(
                                                                              isStrechedDropDown3 ? IconApp.arrowUpCircle : IconApp.arrowDownCircle,
                                                                              height: 20,
                                                                            )),
                                                                      ],
                                                                    )),
                                                              ),
                                                              ExpandedSection(
                                                                expand:
                                                                    isStrechedDropDown3,
                                                                height: 100,
                                                                child:
                                                                    MyScrollbar(
                                                                  builder: (context, scrollController2) => ListView
                                                                      .builder(
                                                                          padding: EdgeInsets.all(
                                                                              0),
                                                                          controller:
                                                                              scrollController2,
                                                                          shrinkWrap:
                                                                              true,
                                                                          itemCount: bairroModel
                                                                              .length,
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            return RadioListTile(
                                                                                title: Text(bairroModel[index].nomeBairro.toString()),
                                                                                value: index,
                                                                                groupValue: groupValue3,
                                                                                onChanged: (val) {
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
                                                    CustomInput()
                                                        .defaultFormInputLabal(
                                                            'Celular'),
                                                    SizedBox(
                                                        height: height * 0.003),
                                                    CustomInput()
                                                        .formInputPrefixAndTextPrefixIcon(
                                                            height,
                                                            width,
                                                            phoneNumberNicController,
                                                            Ionicons.call,
                                                            'text',
                                                            'Número de Celular'),
                                                    SizedBox(
                                                        height: height * 0.003),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : showNicValidatedDetails
                                          ? AnimatedOpacity(
                                              opacity: visible ? 0.0 : 1.0,
                                              duration: const Duration(
                                                  milliseconds: 500),
                                              child: Column(children: [
                                                widget.isImmobileValidate
                                                    ? Container(
                                                        height: height * 0.05,
                                                        decoration:
                                                            DefaultAppTheme()
                                                                .formContainerStyle(),
                                                        child: Center(
                                                          child: Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .center,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              Text(
                                                                '$nicDescription, ',
                                                                style: DefaultAppTheme()
                                                                    .formTitleTextStyle(),
                                                              ),
                                                              foundFixedStoreCount ==
                                                                      0
                                                                  ? Text(
                                                                      "$foundimovelText imoveis encontrado.")
                                                                  : Text(
                                                                      "$foundFixedStoreCount estabelecimeto encontrado."),
                                                              SizedBox(
                                                                width: width *
                                                                    0.02,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      )
                                                    : Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            '$nicDescription, ',
                                                            style: DefaultAppTheme()
                                                                .formTitleTextStyle(),
                                                          ),
                                                          widget.isLandForm
                                                              ? const SizedBox
                                                                  .shrink()
                                                              : foundFixedStoreCount ==
                                                                      0
                                                                  ? Text(
                                                                      "$foundimovelText imoveis encontrado.")
                                                                  : Text(
                                                                      "$foundFixedStoreCount estabelecimeto encontrado."),
                                                        ],
                                                      ),
                                              ]),
                                            )
                                          : validateOtp
                                              ? AnimatedOpacity(
                                                  // If the widget is visible, animate to 0.0 (invisible).
                                                  // If the widget is hidden, animate to 1.0 (fully visible).
                                                  opacity: visible ? 1.0 : 0.0,
                                                  duration: const Duration(
                                                      milliseconds: 500),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      CustomInput()
                                                          .defaultFormInputLabal(
                                                              'Código OTP enviado para o número *****${phoneNumberNicController.text.substring(phoneNumberNicController.text.length - 3)}'),
                                                      SizedBox(
                                                          height:
                                                              height * 0.007),
                                                      // CustomInput().formInputPrefixIcon(
                                                      //     height,
                                                      //     width,
                                                      //     memberNicController,
                                                      //     Ionicons.id_card,
                                                      //     'number',
                                                      //     'Número de Identificação Cadastral'),
                                                      // SizedBox(height: height * 0.01),
                                                      Pinput(
                                                        length: 5,
                                                        // defaultPinTheme: defaultPinTheme,
                                                        // focusedPinTheme: focusedPinTheme,
                                                        // submittedPinTheme: submittedPinTheme,

                                                        showCursor: true,
                                                        // onChanged: (value) {
                                                        //   print("Onchnage otp oinput ${value}");
                                                        // },
                                                        onCompleted: (pin) => {
                                                          otpCodeText =
                                                              pin.toString(),
                                                          print(pin),
                                                          loading
                                                              ? const SizedBox()
                                                              : sendTheOTPCdoe(),
                                                        },
                                                      ),
                                                      SizedBox(
                                                          height:
                                                              height * 0.02),
                                                    ],
                                                  ),
                                                )
                                              : AnimatedOpacity(
                                                  // If the widget is visible, animate to 0.0 (invisible).
                                                  // If the widget is hidden, animate to 1.0 (fully visible).
                                                  opacity: visible ? 1.0 : 0.0,
                                                  duration: const Duration(
                                                      milliseconds: 500),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      // CustomInput()
                                                      //     .defaultFormInputLabal('NIC'),
                                                      // SizedBox(height: height * 0.003),
                                                      // CustomInput().formInputPrefixIcon(
                                                      //     height,
                                                      //     width,
                                                      //     memberNicController,
                                                      //     Ionicons.id_card,
                                                      //     'number',
                                                      //     'Número de Identificação Cadastral'),
                                                      // SizedBox(height: height * 0.01),
                                                      CustomInput()
                                                          .defaultFormInputLabal(
                                                              'Celular'),
                                                      SizedBox(
                                                          height:
                                                              height * 0.003),
                                                      CustomInput()
                                                          .formInputPrefixAndTextPrefixIcon(
                                                              height,
                                                              width,
                                                              phoneNumberNicController,
                                                              Ionicons.call,
                                                              'number',
                                                              'Número de Celular'),
                                                      SizedBox(
                                                          height:
                                                              height * 0.02),
                                                    ],
                                                  ),
                                                ),

                              // CustomInput().defaultFormInputLabal('NIC'),
                              // SizedBox(height: height * 0.003),
                              // CustomInput().formInputPrefixIcon(
                              //     height,
                              //     width,
                              //     memberNicController,
                              //     Ionicons.id_card,
                              //     'text',
                              //     'Número de Identificação Cadastral'),
                              // SizedBox(height: height * 0.05),
                              SizedBox(
                                width: width * 1,
                                child: ElevatedButton.icon(
                                  icon: const SizedBox.shrink(),
                                  style: DefaultAppTheme().buttonFormStyle(),
                                  label: Padding(
                                    padding:
                                        EdgeInsets.fromLTRB(20, 10, 20, 10),
                                    child: loading
                                        ? LoadingIndicator.simpleLoading()
                                        : Text(
                                            nicSuccess
                                                ? foundFixedStoreCount > 0
                                                    ? "Ver Estabelecimentos"
                                                    : foundimovelText > 0
                                                        ? "Ver Imóveis"
                                                        : "Formulário"
                                                : nicRegistrationControl
                                                    ? "Cadastrar munícipe"
                                                    : "Verificar",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 15),
                                          ),
                                  ),
                                  onPressed: () {
                                    loading
                                        ? const SizedBox.shrink()
                                        : validateOtp
                                            ? sendTheOTPCdoe()
                                            : nicSuccess
                                                ? redirectToForm()
                                                : nicRegistrationControl
                                                    ? registeerNic()
                                                    : verifyNic();

                                    // Navigator.of(context).pop();
                                    // Navigator.of(context)
                                    //     .pushNamed('/matriz_predial_form');
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      // CustomDivider().textDivider('OU'),
                      // Center(
                      //   child: Text("Cadastrar"),
                      // ),
                    ],
                  ),
                ),
              ),
            )),
      ),
    );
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

  sendTheOTPCdoe() async {
    setState(() {
      loading = true;
    });
    // SharedPreferences prefs = await SharedPreferences.getInstance();
    // var contact = prefs.getString(PreferencesKeys.userContact);
    var data = <String, dynamic>{};
    data['contact'] = '258${phoneNumberNicController.text}';
    data['otp_code'] = otpCodeText;
    var resp = await AuthRequest().sendOtpVerification(data);
    var jsonresp = jsonDecode(resp);
    if (jsonresp['valid']) {
      setState(() {
        loading = false;
        showNicValidatedDetails = true;
        visible = false;
        reduceAnimatedSize = true;
        nicSuccess = true;
        validateOtp = false;
      });
      // redirectToDasboard();
    } else {
      setState(() {
        loading = false;
        errorDescription = jsonresp['message'];
        animatedHeight = 0.04;
      });
      startTimer();
      // var snackBar = CustomSnackBar().errorSnackBar(jsonresp['message']);
      // showSnackBar(snackBar);
    }
  }

  verifyNic() async {
    if (phoneNumberNicController.text.isEmpty) {
      setState(() {
        errorDescription = 'Digite o número de celular';
        animatedHeight = 0.04;
      });
      startTimer();
    } else {
      if (!nicSuccess) {
        setState(() {
          loading = true;
        });
        SharedPreferences prefs = await SharedPreferences.getInstance();
        var agenteMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
        var resp = await NicRequests().verify(
            memberNicController.text,
            '258${phoneNumberNicController.text}',
            agenteMunicipio,
            widget.isFixedStoreValidate);
        var jsonresp = jsonDecode(resp);

        if (jsonresp['is_valid']) {
          var send_otp = jsonresp['sended'];

          await SystemServices().saveNicInPreferences(
              jsonresp['nic'].toString(),
              jsonresp['full_name'],
              phoneNumberNicController.text);
          if (widget.isImmobileValidate) {
            if (jsonresp['total_immobile'] >= 1) {
              prefs.setString(PreferencesKeys.userImoveis,
                  jsonEncode(jsonresp['immobile']));
            }
            if (send_otp) {
              setState(() {
                nicDescription = jsonresp['full_name'];
                foundimovelText = jsonresp['total_immobile'];
                errorDescription = jsonresp['message'];
              });
            } else {
              setState(() {
                nicDescription = jsonresp['full_name'];
                foundimovelText = jsonresp['total_immobile'];
                loading = false;
                showNicValidatedDetails = true;
                visible = false;
                reduceAnimatedSize = true;
                nicSuccess = true;
                validateOtp = false;
                errorDescription = jsonresp['message'];
              });
            }
          } else if (widget.isFixedStoreValidate) {
            print("Validate fixed store $jsonresp");
            if (jsonresp['total_fixed_store'] >= 1) {
              prefs.setString(PreferencesKeys.userFixedStore,
                  jsonEncode(jsonresp['fixed_store']));
            }

            if (send_otp) {
              setState(() {
                validateOtp = jsonresp['sended'];
                nicDescription = jsonresp['full_name'];
                foundFixedStoreCount = jsonresp['total_fixed_store'];
                errorDescription = jsonresp['message'];
                loading = false;
              });
            } else {
              setState(() {
                // validateOtp = jsonresp['sended'];
                nicDescription = jsonresp['full_name'];
                foundFixedStoreCount = jsonresp['total_fixed_store'];
                errorDescription = jsonresp['message'];
                loading = false;
                // Cancel OTP
                showNicValidatedDetails = true;
                visible = false;
                reduceAnimatedSize = true;
                nicSuccess = true;
                validateOtp = false;
              });
            }
            setState(() {
              // validateOtp = jsonresp['sended'];
              nicDescription = jsonresp['full_name'];
              foundFixedStoreCount = jsonresp['total_fixed_store'];
              errorDescription = jsonresp['message'];
              loading = false;
              // Cancel OTP
              showNicValidatedDetails = true;
              visible = false;
              reduceAnimatedSize = true;
              nicSuccess = true;
              validateOtp = false;
            });
          } else {
            setState(() {
              validateOtp = jsonresp['sended'];
              nicDescription = jsonresp['full_name'];
              showNicValidatedDetails = true;
              visible = false;
              reduceAnimatedSize = true;
              nicSuccess = true;
              errorDescription = jsonresp['message'];
              // animatedHeight = 0.04;
              // animatedWidth = 0.7;
            });
          }

          // startTimer();
        } else {
          var snackBar = CustomSnackBar().errorSnackBar(jsonresp['message']);
          setState(() {
            errorDescription = jsonresp['message'];
            animatedHeight = 0.04;
          });
          startTimer();
          // showSnackBar(snackBar);
        }
        setState(() {
          loading = false;
        });
      }
    }
  }

  registeerNic() async {
    if (!nicSuccess) {
      setState(() {
        loading = true;
      });
      if (verifyRegistrationFields()) {
        var resp = await NicRequests().register(
            firstNameNicController.text,
            lastNameNicController.text,
            '258${phoneNumberNicController.text}',
            groupValueMunCode,
            bairroController.text,
            companyNameNicController.text,
            stringAccountTypeText, "", "", "");
        var jsonresp = jsonDecode(resp);

        if (jsonresp['created']) {
          await SystemServices().saveNicInPreferences(jsonresp['nic'],
              jsonresp['message'], phoneNumberNicController.text);
          setState(() {
            nicDescription = jsonresp['nic'];
            errorDescription = jsonresp['message'];
            visible = false;
            reduceAnimatedSize = true;
            animatedResgistrationSize = false;
            showNicDetails = true;
            nicSuccess = true;
            animatedHeight = 0.04;
            animatedWidth = 0.7;
          });
          startTimer();
        } else {
          setState(() {
            errorDescription = jsonresp['message'];
            animatedHeight = 0.04;
            animatedWidth = 0.7;
          });
          startTimer();
        }
      }

      setState(() {
        loading = false;
      });
    }
  }

  bool verifyRegistrationFields() {
    if (stringAccountTypeText == '2') {
      if (firstNameNicController.text.isEmpty ||
          lastNameNicController.text.isEmpty ||
          companyNameNicController.text.isEmpty ||
          phoneNumberNicController.text.isEmpty ||
          groupValueMunCode.isEmpty ||
          bairroTextControl.isEmpty) {
        setState(() {
          errorDescription = 'Por favor, preencha todos os campos';
          animatedHeight = 0.04;
          animatedWidth = 0.7;
        });
        startTimer();
        return false;
      } else {
        return true;
      }
    } else {
      if (firstNameNicController.text.isEmpty ||
          lastNameNicController.text.isEmpty ||
          phoneNumberNicController.text.isEmpty ||
          groupValueMunCode.isEmpty ||
          bairroTextControl.isEmpty) {
        setState(() {
          errorDescription = 'Por favor, preencha todos os campos';
          animatedHeight = 0.04;
          animatedWidth = 0.7;
        });
        startTimer();
        return false;
      } else {
        return true;
      }
    }
  }

  void startTimer() {
    int _start = 4;
    const oneSec = const Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
            animatedHeight = 0;
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  redirectToForm() {
    Navigator.of(context).pop();
    if (widget.directRedirection) {
      Navigator.of(context).pushNamed(widget.routeName);
    } else {
      if (foundimovelText > 0) {
        Navigator.of(context).pushNamed('/immobile_list_page');
      } else if (foundFixedStoreCount > 0) {
        Navigator.of(context).pushNamed('/fixed_store_list_page');
      } else {
        Navigator.of(context).pushNamed(widget.routeName);
      }
    }
  }

  showSnackBar(snackBar) {
    ScaffoldMessenger.of(widget.builderContext).showSnackBar(snackBar);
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
