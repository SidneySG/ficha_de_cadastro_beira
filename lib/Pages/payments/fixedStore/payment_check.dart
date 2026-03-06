import 'dart:convert';

import 'package:chokwe_forms/Models/tax_payments.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/requests/nic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/immobile_card.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentCheckFixedStorePage extends StatefulWidget {
  const PaymentCheckFixedStorePage({super.key});

  @override
  State<PaymentCheckFixedStorePage> createState() =>
      _PaymentCheckFixedStorePageState();
}

class _PaymentCheckFixedStorePageState
    extends State<PaymentCheckFixedStorePage> {
  TextEditingController amountToPayController = TextEditingController();
  TextEditingController phoneNumberToPayController = TextEditingController();
  List<TaxPaymentsModel> paymentDetailsList = [];
  final formatCurrency = NumberFormat.currency(symbol: "");
  bool loading = false;
  String fullName = '';
  String walletDescription = '';
  String walletName = '';
  String walletIcon = '';
  bool mpesaSelected = false;
  bool emolaSelected = false;
  bool cashSelected = false;
  bool paymentMethodSelected = false;
  bool paymentProcessLoading = false;
  bool showNumericPaymentMethod = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getPaymentsRefDetails();
    initialValidate();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, "Taxas"),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: Padding(
        padding: EdgeInsets.only(top: 20, left: 10, right: 10),
        child: Container(
          padding: EdgeInsets.all(7),
          height: height * 0.8,
          width: width * 1,
          decoration: DefaultAppTheme().formContainerStyle(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "$fullName - ",
                          style: DefaultAppTheme().formTitleTextStyle(),
                        ),
                        Text(
                          "Por pagar",
                          style:
                              DefaultAppTheme().descriptionSizedTextStyle(12.0),
                        ),
                      ],
                    ),
                    InfoPopupWidget(
                      contentTitle: StringsConst.immobileListDesc,
                      contentTheme: InfoPopupContentTheme(
                        infoContainerBackgroundColor:
                            DefaultAppTheme.bgColorPages,
                        infoTextStyle:
                            DefaultAppTheme().descriptionSizedTextStyle(12.0),
                        contentPadding: const EdgeInsets.all(8),
                        contentBorderRadius:
                            BorderRadius.all(Radius.circular(7)),
                        infoTextAlign: TextAlign.center,
                      ),
                      dismissTriggerBehavior:
                          PopupDismissTriggerBehavior.onTapArea,
                      // areaBackgroundColor: const Color.fromARGB(20, 255, 193, 7),
                      indicatorOffset: Offset.zero,
                      contentOffset: Offset.zero,
                      child: Icon(
                        Ionicons.information_circle,
                        color: DefaultAppTheme.iconFieldIconColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: height * 0.02,
                ),
                // GestureDetector(
                //   child: CustomCard().landSolicitations(
                //     height,
                //     'Teste Pagamento',
                //     // getImmobileDate(fixedStore[index])),
                //     '1.0.2',
                //   ),
                //   onTap: () {
                //     // Navigator.of(context)
                //     //     .pushNamed('/terreno_form_maputo', arguments: '2');
                //     // showPaymentMethod(height, width);
                //   },
                // ),
                loading
                    ? Center(
                        child: LoadingIndicator.simpleLoading(
                            color: DefaultAppTheme.iconFieldIconColor),
                      )
                    : paymentDetailsList.isEmpty
                        ? Center(
                            child: Text(
                              "Nenhuma divida encontrada",
                              style: DefaultAppTheme()
                                  .descriptionSizedTextStyle(15.0),
                            ),
                          )
                        : Container(
                            padding: EdgeInsets.only(bottom: 5),
                            height: height * 0.75,
                            child: ListView.builder(
                                scrollDirection: Axis.vertical,
                                shrinkWrap: true,
                                itemCount: paymentDetailsList.length,
                                itemBuilder: (BuildContext context, int index) {
                                  return GestureDetector(
                                      onTap: () {
                                        // print("Toched in IMMOBILE");
                                        // setState(() {
                                        //   controlVerifyRequest = 0;
                                        // });
                                        showPaymentMethod(height, width,
                                            paymentDetailsList[index]);
                                      },
                                      child: CustomCard().taxPaymentCard(
                                        height,
                                        paymentDetailsList[index]
                                            .descricao
                                            .toString(),
                                        '${formatCurrency.format(paymentDetailsList[index].totalPagar)} MT',
                                        paymentDetailsList[index]
                                            .referencia
                                            .toString(),
                                      ));
                                }),
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  getPaymentsRefDetails() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var userNic = prefs.getString(PreferencesKeys.userNic);
    var contactMonicipe = prefs.getString(PreferencesKeys.userContactMonicipe);
    var agenteMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    fullName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;
    var data = <String, dynamic>{};
    data['nic'] = userNic;
    data['municipio_id'] = agenteMunicipio;

    var resp = await NicRequests().verifyAndGetPaymentDetails(data);
    var jsonresp = jsonDecode(resp);
    print("Payments $jsonresp");
    setState(() {
      if (jsonresp.containsKey('data')) {
        jsonresp['data'].forEach(
            (item) => paymentDetailsList.add(TaxPaymentsModel.fromJson(item)));
      }

      loading = false;
    });
  }

  showPaymentMethod(height, width, payment) {
    return showDialog<void>(
        context: context,
        barrierDismissible: false, // user must tap button!
        builder: (BuildContext context) =>
            StatefulBuilder(builder: (context, setState) {
              print("Verify control payment request ");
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
                    'Escolha o método de pagamento!',
                    style:
                        DefaultAppTheme().descriptionSizedTextStyleBlack(17.0),
                    textAlign: TextAlign.center,
                  ),
                ),
                content: SingleChildScrollView(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                        child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              walletName = "M-pesa";
                              walletDescription = "mpesa";
                              walletIcon = IconApp.mpesaIcon;
                              mpesaSelected = true;
                              emolaSelected = false;
                              cashSelected = false;
                              paymentMethodSelected = true;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                                color: DefaultAppTheme.bgColorPages,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0)),
                                border: Border.all(
                                  style: mpesaSelected
                                      ? BorderStyle.solid
                                      : BorderStyle.none,
                                  width: 2,
                                  color: DefaultAppTheme.baseColor,
                                )),
                            child: Text("M-Pesa"),
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              walletDescription = "emola";
                              walletName = "E-mola";
                              walletIcon = IconApp.emolaIcon;
                              emolaSelected = true;
                              mpesaSelected = false;
                              cashSelected = false;
                              paymentMethodSelected = true;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.all(8.0),
                            decoration: BoxDecoration(
                                color: DefaultAppTheme.bgColorPages,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.0)),
                                border: Border.all(
                                  style: emolaSelected
                                      ? BorderStyle.solid
                                      : BorderStyle.none,
                                  width: 2,
                                  color: DefaultAppTheme.baseColor,
                                )),
                            child: Text("E-mola"),
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        showNumericPaymentMethod
                            ? GestureDetector(
                                onTap: () {
                                  setState(() {
                                    emolaSelected = false;
                                    mpesaSelected = false;
                                    cashSelected = true;
                                    paymentMethodSelected = true;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(8.0),
                                  decoration: BoxDecoration(
                                      color: DefaultAppTheme.bgColorPages,
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(10.0)),
                                      border: Border.all(
                                        style: cashSelected
                                            ? BorderStyle.solid
                                            : BorderStyle.none,
                                        width: 2,
                                        color: DefaultAppTheme.baseColor,
                                      )),
                                  child: Text("Numerário"),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ],
                    )),
                    SizedBox(
                      height: (mpesaSelected || emolaSelected) ? 10 : 0,
                    ),
                    // cashSelected
                    //     ? CustomInput().formInputWithPlaceholder(height, width,
                    //         amountToPayController, 'number', 'Valor a pagar')
                    //     : const SizedBox.shrink(),
                    (mpesaSelected || emolaSelected)
                        ? CustomInput().formInputPrefixAndTextPrefixIconSized(
                            height,
                            width,
                            phoneNumberToPayController,
                            Ionicons.call,
                            'text',
                            'Número a Debitar')
                        : const SizedBox.shrink(),
                  ],
                )),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      "Processar",
                      style: DefaultAppTheme()
                          .sucessDescriptionSizedTextStyle(15.0),
                    ),
                    onPressed: () {
                      if (cashSelected || mpesaSelected || emolaSelected) {
                        Navigator.of(context).pop();
                        redirectToCheckOutPage(payment);
                      }
                      mpesaSelected = false;
                      emolaSelected = false;
                      cashSelected = false;
                      paymentMethodSelected = false;
                      amountToPayController.clear();
                      phoneNumberToPayController.clear();
                    },
                  ),
                ],
              );
            }));
  }

  initialValidate() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var contactMonicipe = prefs.getString(PreferencesKeys.userContactMonicipe);
    var resp = SystemServices().validateCarrierPhoneNumber(contactMonicipe);
    var agenteMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    if (agenteMunicipio == "18") {
      setState(() {
        showNumericPaymentMethod = false;
      });
    }
    if (resp['is_vodacom']) {
      setState(() {
        phoneNumberToPayController.text = contactMonicipe!.substring(3, 12);
      });
    }
  }

  redirectToCheckOutPage(payments) {
    var data = <String, dynamic>{};
    data['mpesa_selected'] = mpesaSelected;
    data['cash_selected'] = cashSelected;
    data['payment_detail'] = payments;
    data['number_to_pay'] = phoneNumberToPayController.text;
    data['wallet_asset_icon'] = walletIcon;
    data['wallet_name'] = walletName;
    data['wallet_description'] = walletDescription;

    Navigator.of(context).pushNamed('/check_out_page', arguments: data);
  }
}
