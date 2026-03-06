import 'dart:convert';
import 'dart:typed_data';

import 'package:chokwe_forms/Models/other_tax_model.dart';
import 'package:chokwe_forms/Models/payment_tax_model.dart';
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
import 'package:chokwe_forms/components/widget/immobile_card.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:chokwe_forms/components/widget/success_page.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OthersFormValidationPage extends StatefulWidget {
  const OthersFormValidationPage({super.key});

  @override
  State<OthersFormValidationPage> createState() =>
      _OthersFormValidationPageState();
}

class _OthersFormValidationPageState extends State<OthersFormValidationPage> {
  TextEditingController taxQtyController = TextEditingController();
  TextEditingController matriculaController = TextEditingController();
  TextEditingController rentalTimeQtyController = TextEditingController();

  bool taxSelectedControl = false;
  bool taxSelectedControl2 = false;
  bool taxSelectedControl3 = false;
  bool getTaxQty = false;
  bool isConfirmationArea = false;
  bool isSendingData = false;
  bool loading = false;
  bool loadingListTAx = false;
  bool paymentListLoading = false;
  bool savedError = false;
  bool savedSuccess = false;
  int? taxSelectedValControl;
  int? taxSelectedValControl2;
  int? taxSelectedValControl3;
  List<OtherTaxModel> otherTaxList = [];
  List<PaymentListTaxModel> paymentsList = [];
  List dayList = ['Hora', 'Dia'];
  String selectedTax = 'Selecione uma das opções';
  String selectedTaxControl = '';
  String rentalTimeDesc = '';
  String selectedPaymentTax = 'Selecione uma das opções';
  String selectedRentalType = 'Selecione uma das opções';
  String selectedPaymentTaxId = '';
  num baseAmount = 0;
  num baseAmountDefault = 0;
  String fullName = "";
  double locationLat = 0;
  double locationLog = 0;
  final formatCurrency = NumberFormat.currency(symbol: "");

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getInitialData();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.otherFormList),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: Padding(
        padding: EdgeInsets.only(top: 20, left: 10, right: 10),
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
                        ? ConfirmationPageServices()
                            .success(height, "Formulário submetido com sucesso")
                        : isConfirmationArea
                            ? AnimatedOpacity(
                                opacity: isConfirmationArea ? 1.0 : 0.0,
                                duration: const Duration(seconds: 1),
                                child: Padding(
                                  padding: const EdgeInsets.only(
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
                                              isSendingData
                                                  ? const SizedBox()
                                                  : setState(() {
                                                      isConfirmationArea =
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
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Descricao:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(selectedTax,
                                              style: DefaultAppTheme()
                                                  .titleTextStyle()),
                                        ],
                                      ),
                                      // SizedBox(
                                      //   height: height * 0.02,
                                      // ),
                                      // Row(
                                      //   crossAxisAlignment:
                                      //       CrossAxisAlignment.start,
                                      //   mainAxisAlignment:
                                      //       MainAxisAlignment.spaceBetween,
                                      //   children: [
                                      //     Text(
                                      //       "Alugar por:",
                                      //       style: DefaultAppTheme()
                                      //           .titleTextStyle(),
                                      //     ),
                                      //     Text(
                                      //       selectedRentalType == "Dia"
                                      //           ? int.parse(rentalTimeQtyController
                                      //                       .text) >
                                      //                   1
                                      //               ? '${int.parse(rentalTimeQtyController.text)} dias'
                                      //               : '${int.parse(rentalTimeQtyController.text)} dia'
                                      //           : int.parse(rentalTimeQtyController
                                      //                       .text) >
                                      //                   1
                                      //               ? '${int.parse(rentalTimeQtyController.text)} horas'
                                      //               : '${int.parse(rentalTimeQtyController.text)} hora',
                                      //       style: DefaultAppTheme()
                                      //           .titleTextStyle(),
                                      //     ),
                                      //   ],
                                      // ),
                                      getTaxQty
                                          ? Column(
                                              children: [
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
                                                      "Quantidate:",
                                                      style: DefaultAppTheme()
                                                          .titleTextStyle(),
                                                    ),
                                                    Text(
                                                      taxQtyController.text,
                                                      style: DefaultAppTheme()
                                                          .titleTextStyle(),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            )
                                          : const SizedBox.shrink(),
                                      SizedBox(
                                        height: height * 0.02,
                                      ),
                                      Column(
                                        children: [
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
                                                "Matricula:",
                                                style: DefaultAppTheme()
                                                    .titleTextStyle(),
                                              ),
                                              Text(
                                                matriculaController.text,
                                                style: DefaultAppTheme()
                                                    .titleTextStyle(),
                                              ),
                                            ],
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
                                            "Valor base:",
                                            style: DefaultAppTheme()
                                                .titleTextStyle(),
                                          ),
                                          Text(
                                            '${formatCurrency.format(baseAmount)} MT',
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
                                children: [
                                  SizedBox(
                                    height: height * 0.02,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          CustomInput().defaultFormInputLabal(
                                              loadingListTAx
                                                  ? "Carregando Tipos de taxas"
                                                  : 'Tipo de taxa'),
                                          SizedBox(height: height * 0.003),
                                          SizedBox(height: height * 0.003),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                taxSelectedControl2 = false;
                                                taxSelectedControl =
                                                    !taxSelectedControl;
                                              });
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                color: DefaultAppTheme
                                                    .bgInputColor,
                                              ),
                                              child: Column(
                                                children: [
                                                  Container(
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
                                                                selectedTax,
                                                              ),
                                                            ),
                                                          ),
                                                          GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  taxSelectedControl2 =
                                                                      false;
                                                                  taxSelectedControl =
                                                                      !taxSelectedControl;
                                                                });
                                                              },
                                                              child:
                                                                  Image.asset(
                                                                taxSelectedControl
                                                                    ? IconApp
                                                                        .arrowUpCircle
                                                                    : IconApp
                                                                        .arrowDownCircle,
                                                                height: 20,
                                                              )),
                                                        ],
                                                      )),
                                                  ExpandedSection(
                                                    expand: taxSelectedControl,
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
                                                                  otherTaxList
                                                                      .length,
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                return RadioListTile(
                                                                    title: Text(otherTaxList[
                                                                            index]
                                                                        .description
                                                                        .toString()),
                                                                    value:
                                                                        index,
                                                                    groupValue:
                                                                        taxSelectedValControl,
                                                                    onChanged:
                                                                        (val) {
                                                                      setState(
                                                                          () {
                                                                        taxSelectedValControl =
                                                                            val!;
                                                                        selectedTax = otherTaxList[index]
                                                                            .description
                                                                            .toString();
                                                                        selectedTaxControl = otherTaxList[index]
                                                                            .description
                                                                            .toString();
                                                                        getPaymentBayTax(otherTaxList[index]
                                                                            .type
                                                                            .toString());
                                                                      });
                                                                    });
                                                              }),
                                                    ),
                                                  )
                                                ],
                                              ),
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
                                        children: [
                                          CustomInput().defaultFormInputLabal(
                                              paymentListLoading
                                                  ? "Carregando Taxas"
                                                  : 'Taxas'),
                                          SizedBox(height: height * 0.003),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                taxSelectedControl = false;
                                                taxSelectedControl2 =
                                                    !taxSelectedControl2;
                                              });
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                color: DefaultAppTheme
                                                    .bgInputColor,
                                              ),
                                              child: Column(
                                                children: [
                                                  Container(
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
                                                                selectedPaymentTax,
                                                              ),
                                                            ),
                                                          ),
                                                          GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  taxSelectedControl =
                                                                      false;
                                                                  taxSelectedControl2 =
                                                                      !taxSelectedControl2;
                                                                });
                                                              },
                                                              child:
                                                                  Image.asset(
                                                                taxSelectedControl2
                                                                    ? IconApp
                                                                        .arrowUpCircle
                                                                    : IconApp
                                                                        .arrowDownCircle,
                                                                height: 20,
                                                              )),
                                                        ],
                                                      )),
                                                  ExpandedSection(
                                                    expand: taxSelectedControl2,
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
                                                                  paymentsList
                                                                      .length,
                                                              itemBuilder:
                                                                  (context,
                                                                      index) {
                                                                return RadioListTile(
                                                                    title: Text(paymentsList[
                                                                            index]
                                                                        .descricao
                                                                        .toString()),
                                                                    value:
                                                                        index,
                                                                    groupValue:
                                                                        taxSelectedValControl2,
                                                                    onChanged:
                                                                        (val) {
                                                                      setState(
                                                                          () {
                                                                        taxSelectedValControl2 =
                                                                            val!;
                                                                        selectedPaymentTax = paymentsList[index]
                                                                            .descricao
                                                                            .toString();
                                                                        selectedPaymentTaxId = paymentsList[index]
                                                                            .id
                                                                            .toString();
                                                                        baseAmount = double.parse(paymentsList[index]
                                                                            .valorBase
                                                                            .toString());
                                                                        baseAmountDefault = double.parse(paymentsList[index]
                                                                            .valorBase
                                                                            .toString());
                                                                      });
                                                                    });
                                                              }),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      getTaxQty
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(height: height * 0.01),
                                                CustomInput()
                                                    .defaultFormInputLabal(
                                                        'Quantidate'),
                                                SizedBox(
                                                    height: height * 0.003),
                                                CustomInput().defaultFormInput(
                                                    height,
                                                    width,
                                                    taxQtyController,
                                                    'number',
                                                    255),
                                              ],
                                            )
                                          : const SizedBox.shrink(),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: height * 0.01),
                                          CustomInput().defaultFormInputLabal(
                                              'Matricula'),
                                          SizedBox(height: height * 0.003),
                                          CustomInput().defaultFormInput(
                                              height,
                                              width,
                                              matriculaController,
                                              'number',
                                              255),
                                        ],
                                      )
                                      // SizedBox(
                                      //   height: height * 0.02,
                                      // ),
                                      // Column(
                                      //   crossAxisAlignment:
                                      //       CrossAxisAlignment.start,
                                      //   children: [
                                      //     CustomInput().defaultFormInputLabal(
                                      //         'Alugar por'),
                                      //     SizedBox(height: height * 0.003),
                                      //     GestureDetector(
                                      //       onTap: () {
                                      //         setState(() {
                                      //           taxSelectedControl = false;
                                      //           taxSelectedControl2 = false;
                                      //           taxSelectedControl3 =
                                      //               !taxSelectedControl3;
                                      //         });
                                      //       },
                                      //       child: Container(
                                      //         decoration: BoxDecoration(
                                      //           borderRadius:
                                      //               BorderRadius.circular(10),
                                      //           color: DefaultAppTheme
                                      //               .bgInputColor,
                                      //         ),
                                      //         child: Column(
                                      //           children: [
                                      //             Container(
                                      //                 height: height * 0.060,
                                      //                 width: double.infinity,
                                      //                 padding: EdgeInsets.only(
                                      //                     right: 10),
                                      //                 // constraints: BoxConstraints(
                                      //                 //     // minHeight: 45,
                                      //                 //     // minWidth: double.infinity,
                                      //                 //     ),
                                      //                 // alignment: Alignment.center,
                                      //                 child: Row(
                                      //                   mainAxisAlignment:
                                      //                       MainAxisAlignment
                                      //                           .spaceBetween,
                                      //                   children: [
                                      //                     Expanded(
                                      //                       child: Padding(
                                      //                         padding:
                                      //                             const EdgeInsets
                                      //                                 .symmetric(
                                      //                                 horizontal:
                                      //                                     20,
                                      //                                 vertical:
                                      //                                     10),
                                      //                         child: Text(
                                      //                           selectedRentalType,
                                      //                         ),
                                      //                       ),
                                      //                     ),
                                      //                     GestureDetector(
                                      //                         onTap: () {
                                      //                           setState(() {
                                      //                             taxSelectedControl =
                                      //                                 false;
                                      //                             taxSelectedControl2 =
                                      //                                 false;
                                      //                             taxSelectedControl3 =
                                      //                                 !taxSelectedControl3;
                                      //                           });
                                      //                         },
                                      //                         child:
                                      //                             Image.asset(
                                      //                           taxSelectedControl3
                                      //                               ? IconApp
                                      //                                   .arrowUpCircle
                                      //                               : IconApp
                                      //                                   .arrowDownCircle,
                                      //                           height: 20,
                                      //                         )),
                                      //                   ],
                                      //                 )),
                                      //             ExpandedSection(
                                      //               expand: taxSelectedControl3,
                                      //               height: 100,
                                      //               child: MyScrollbar(
                                      //                 builder: (context,
                                      //                         scrollController2) =>
                                      //                     ListView.builder(
                                      //                         padding:
                                      //                             EdgeInsets
                                      //                                 .all(0),
                                      //                         controller:
                                      //                             scrollController2,
                                      //                         shrinkWrap: true,
                                      //                         itemCount: dayList
                                      //                             .length,
                                      //                         itemBuilder:
                                      //                             (context,
                                      //                                 index) {
                                      //                           return RadioListTile(
                                      //                               title: Text(
                                      //                                   dayList[index]
                                      //                                       .toString()),
                                      //                               value:
                                      //                                   index,
                                      //                               groupValue:
                                      //                                   taxSelectedValControl3,
                                      //                               onChanged:
                                      //                                   (val) {
                                      //                                 setState(
                                      //                                     () {
                                      //                                   taxSelectedValControl3 =
                                      //                                       val!;
                                      //                                   selectedRentalType =
                                      //                                       dayList[index].toString();
                                      //                                   print(
                                      //                                       "The rental type ${dayList[index].toString()}");
                                      //                                 });
                                      //                                 setRentalType(
                                      //                                     selectedRentalType);
                                      //                               });
                                      //                         }),
                                      //               ),
                                      //             )
                                      //           ],
                                      //         ),
                                      //       ),
                                      //     ),
                                      //   ],
                                      // ),
                                      // SizedBox(
                                      //   height: height * 0.02,
                                      // ),
                                      // CustomInput().defaultFormInputLabal(
                                      //     'Número de ${rentalTimeDesc}'),
                                      // SizedBox(height: height * 0.003),
                                      // CustomInput().defaultFormInput(
                                      //     height,
                                      //     width,
                                      //     rentalTimeQtyController,
                                      //     'number',
                                      //     255),
                                      // Container(
                                      //     padding: EdgeInsets.only(bottom: 5),
                                      //     height: height * 0.75,
                                      //     child: ListView.builder(
                                      //         scrollDirection: Axis.vertical,
                                      //         shrinkWrap: true,
                                      //         itemCount: paymentsList == []
                                      //             ? 1
                                      //             : paymentsList.length,
                                      //         itemBuilder: (BuildContext context,
                                      //             int index) {
                                      //           return GestureDetector(
                                      //               onTap: () {
                                      //                 print("Toched in IMMOBILE");
                                      //                 PaymentListTaxModel store =
                                      //                     paymentsList[index];

                                      //                 // Navigator.push(
                                      //                 //     context,
                                      //                 //     MaterialPageRoute(
                                      //                 //         builder: (_) =>
                                      //                 //             BancaFixaEditForm(
                                      //                 //               fixedStore: store,
                                      //                 //             )));
                                      //               },
                                      //               child:
                                      //                   CustomCard().fixedStoreCard(
                                      //                 height,
                                      //                 paymentsList[index]
                                      //                     .descricao
                                      //                     .toString(),
                                      //                 // getImmobileDate(fixedStore[index])),
                                      //                 paymentsList[index]
                                      //                     .valorBase
                                      //                     .toString(),
                                      //               ));
                                      //         }),
                                      //   ),
                                    ],
                                  ),
                                ],
                              ),
              ),
            ),
            SizedBox(height: height * 0.02),
            savedSuccess
                ? const SizedBox.shrink()
                : SizedBox(
                    width: width * 1,
                    child: ElevatedButton.icon(
                      icon: const SizedBox.shrink(),
                      style: DefaultAppTheme()
                          .buttonFormStyle(loading: isSendingData),
                      label: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        child: isSendingData
                            ? LoadingIndicator.simpleLoading()
                            : Text(
                                savedError
                                    ? "Voltar"
                                    : isConfirmationArea
                                        ? "Confirmo"
                                        : "Submeter",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                      ),
                      onPressed: () {
                        validadeFormFields()
                            ? isSendingData
                                ? SizedBox.shrink()
                                : savedError
                                    ? setState(() {
                                        isConfirmationArea = false;
                                        savedError = false;
                                        savedSuccess = false;
                                      })
                                    : isConfirmationArea
                                        ? sendData()
                                        : setState(() {
                                            calculateAmount();
                                            isConfirmationArea = true;
                                          })
                            : SizedBox.shrink();
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  getInitialData() async {
    setState(() {
      loadingListTAx = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    fullName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;
    var data = <String, dynamic>{};
    data['other_tax_type'] = 'generic';
    var resp = await GenericRequest().getOtherTaxList(data);
    print("Total tax $resp");
    var respData = jsonDecode(resp);

    setState(() {
      respData
          .forEach((item) => otherTaxList.add(OtherTaxModel.fromJson(item)));
      loadingListTAx = false;
    });
  }

  getPaymentBayTax(type) async {
    setState(() {
      paymentListLoading = true;
      selectedPaymentTax = 'Selecione uma das opções';
      paymentsList = [];
    });
    var data = <String, dynamic>{};
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    data['tax_type'] = type;
    data['municipio_id'] = agentMunicipio;
    var resp = await GenericRequest().getPaymentTaxList(data);
    var respData = jsonDecode(resp);
    print("Tax from db $respData");
    setState(() {
      if (respData.containsKey('data')) {
        if (type != '1') {
          getTaxQty = true;
        } else {
          getTaxQty = false;
        }
        respData['data'].forEach(
            (item) => paymentsList.add(PaymentListTaxModel.fromJson(item)));
      }

      paymentListLoading = false;
    });
  }

  bool validadeFormFields() {
    if (selectedTaxControl.isEmpty ||
        selectedPaymentTaxId.isEmpty ||
        matriculaController.text.isEmpty) {
      var snackBar =
          CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos');
      showSnackBar(snackBar);
      return false;
    } else {
      if (getTaxQty) {
        if (taxQtyController.text.isEmpty) {
          var snackBar = CustomSnackBar()
              .errorSnackBar('Por favor, preencha todos os campos');
          showSnackBar(snackBar);
          return false;
        } else {
          return true;
        }
      }
      return true;
    }
  }

  showSnackBar(snackBar) {
    // widget.snakBarKey.currentState!.showSnackBar(snackBar);
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  sendData() async {
    setState(() {
      isSendingData = true;
    });
    await trackLocation();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var formVersion = prefs.getInt(PreferencesKeys.bancaFixaFormVersionKey);
    var nic = prefs.getString(PreferencesKeys.userNic);
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);

    var agente = prefs.getString(PreferencesKeys.stmUserId);
    var formData = <String, dynamic>{};
    formData['municipio'] = agentMunicipio;
    formData['contruibuinte'] = nic;
    formData['matricula'] = matriculaController.text;
    formData['latitude'] = locationLat;
    formData['longitude'] = locationLog;
    formData['amount'] = baseAmount;
    formData['agente'] = agente;
    formData['tax_id'] = selectedPaymentTaxId;
    formData['form_id'] = UUIDService().formID(formVersion!);
    var resp = await GenericRequest().createPaymentTax(formData);
    if (resp == 200) {
      setState(() {
        savedError = false;
        savedSuccess = true;
        isSendingData = false;
      });
    } else {
      setState(() {
        savedError = true;
        savedSuccess = false;
        isSendingData = false;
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

  setRentalType(rentalType) {
    setState(() {
      if (rentalType == 'Dia') {
        rentalTimeDesc = 'dias';
      } else {
        rentalTimeDesc = 'horas';
      }
    });
  }

  calculateAmount() {
    var hours = 0;
    num amount = 0;
    // if (rentalTimeDesc == 'Dia') {
    //   hours = int.parse(rentalTimeQtyController.text) * 24;
    // } else {
    //   hours = int.parse(rentalTimeQtyController.text);
    // }
    setState(() {
      amount = baseAmountDefault;
      if (getTaxQty) {
        amount = amount * int.parse(taxQtyController.text);
      }
      baseAmount = amount;
    });
  }
}
