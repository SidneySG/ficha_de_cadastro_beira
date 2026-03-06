import 'dart:convert';

import 'package:chokwe_forms/Models/tax_payments.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/custom_widget.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckOutPage extends StatefulWidget {
  CheckOutPage({super.key, required this.paymentInfo});
  var paymentInfo;
  @override
  State<CheckOutPage> createState() => _CheckOutPageState();
}

class _CheckOutPageState extends State<CheckOutPage>
    with TickerProviderStateMixin {
  TaxPaymentsModel? paymentDetails;
  final formatCurrency = NumberFormat.currency(symbol: "");
  TextEditingController phoneNumberToPayController = TextEditingController();
  TextEditingController amountToPayController = TextEditingController();
  AnimationController? _animationController;
  bool showNumberImput = false;
  bool showAmountImput = false;
  bool paymentProcessLoading = false;
  String phoneNumber = "";
  String municipeName = "";
  String contactMonicipe = "";
  num amountToPay = 0;
  num debitAmount = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initialValidation();
    _animationController = BottomSheet.createAnimationController(this);
    _animationController!.duration = Duration(milliseconds: 500);
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.checkOutPage),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: Padding(
        padding: EdgeInsets.only(top: 20, left: 10, right: 10),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(7),
              height: height * 0.75,
              width: width * 1,
              decoration: DefaultAppTheme().formContainerStyle(),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 370,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10.0),
                              decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(15.0)),
                                  color:
                                      DefaultAppTheme.checkOutPersonCardColor),
                              child: Image.asset(
                                IconApp.personIcon,
                                height: 35,
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Munícipe",
                                  style: DefaultAppTheme()
                                      .formTextLabelSizedStyle(10.0),
                                ),
                                Text(
                                  municipeName,
                                  style: DefaultAppTheme()
                                      .titleTextSizedStyle(16.0),
                                ),
                                Text(
                                  contactMonicipe,
                                  style: DefaultAppTheme().formTextLabelStyle(),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(10.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(
                              color: DefaultAppTheme.loadingContainer1Color,
                              width: 1,
                              style: BorderStyle.solid),
                        ),
                        width: 370,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomWidget().descriptionReport("Descrição",
                                paymentDetails!.descricao.toString()),
                            SizedBox(height: 2),
                            CustomWidget().descriptionReport("Referência",
                                paymentDetails!.referencia.toString()),
                            SizedBox(height: 5),
                            CustomWidget().descriptionReportTitle(
                                "Total em dívida  ",
                                '${formatCurrency.format(paymentDetails!.totalPagar)} MT'),
                            CustomWidget().descriptionReportTitle("",
                                '= ${formatCurrency.format(debitAmount)} MT'),
                            SizedBox(height: 5),
                            Divider(
                              // height: 90,
                              color: DefaultAppTheme.loadingContainer1Color,
                              // thickness: 1,
                              indent: 10,
                              endIndent: 10,
                            ),
                            SizedBox(height: 15),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Método de pagamento",
                                  style: DefaultAppTheme()
                                      .titleTextSizedStyle(16.0),
                                ),
                                Text("",
                                    style: DefaultAppTheme()
                                        .checkOutTextLabelSizedStyle(13.0)),
                              ],
                            ),
                            SizedBox(height: 5),
                            widget.paymentInfo['cash_selected']
                                ? Padding(
                                    padding: const EdgeInsets.only(left: 15),
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          IconApp.moneyIcon,
                                          height: 30,
                                        ),
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Text(
                                          "Numerário",
                                          style: DefaultAppTheme()
                                              .checkOutTextPaymentMethodSizedStyle(
                                                  14.0),
                                        )
                                      ],
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.only(left: 15),
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          widget
                                              .paymentInfo['wallet_asset_icon'],
                                          height: 30,
                                        ),
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Text(
                                          widget.paymentInfo['wallet_name'],
                                          style: DefaultAppTheme()
                                              .checkOutTextPaymentMethodSizedStyle(
                                                  14.0),
                                        )
                                      ],
                                    ),
                                  ),
                            SizedBox(height: 15),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Detalhes de pagamento",
                                  style: DefaultAppTheme()
                                      .titleTextSizedStyle(16.0),
                                ),
                                // Text("Alterar",
                                //     style: DefaultAppTheme()
                                //         .checkOutTextLabelSizedStyle(13.0)),
                              ],
                            ),
                            SizedBox(height: 5),
                            widget.paymentInfo['cash_selected']
                                ? SizedBox.shrink()
                                : CustomWidget().descriptionEditReport(
                                    "Número a debitar",
                                    phoneNumber,
                                    editLabel,
                                    showNumberImput,
                                    phoneNumberToPayController,
                                    width,
                                    height,
                                    true),
                            SizedBox(height: 2),
                            CustomWidget().descriptionEditReport(
                                "Valor a pagar",
                                '${formatCurrency.format(amountToPay)} MT',
                                editLabel,
                                false,
                                amountToPayController,
                                width,
                                height,
                                false),
                            SizedBox(height: 2),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: height * 0.02),
            SizedBox(
              width: width * 1,
              child: ElevatedButton.icon(
                icon: const SizedBox.shrink(),
                style: DefaultAppTheme()
                    .buttonFormStyle(loading: paymentProcessLoading),
                label: Padding(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: paymentProcessLoading
                      ? LoadingIndicator.simpleLoading()
                      : const Text(
                          "Pagar",
                          style: TextStyle(color: Colors.white, fontSize: 15),
                        ),
                ),
                onPressed: () {
                  setState(() {
                    paymentProcessLoading
                        ? const SizedBox.shrink()
                        : processPayment();
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  initialValidation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    contactMonicipe = prefs.getString(PreferencesKeys.userContactMonicipe)!;
    municipeName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;

    setState(() {
      paymentDetails = widget.paymentInfo['payment_detail'];
      phoneNumber = widget.paymentInfo['number_to_pay'];
      phoneNumberToPayController.text = widget.paymentInfo['number_to_pay'];
      amountToPay = paymentDetails!.totalPagar!;
      amountToPayController.text = paymentDetails!.totalPagar.toString();
    });
  }

  editLabel(width, height, isPhoneNumber) {
    showEditAreaArea(width, height, isPhoneNumber);
    setState(() {
      showNumberImput = !showNumberImput;
    });
  }

  showEditAreaArea(width, height, isPhoneNumber) {
    return showModalBottomSheet<dynamic>(
        useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.5),
        isScrollControlled: true,
        context: context,
        transitionAnimationController: _animationController,
        builder: (BuildContext bc) {
          return ConstrainedBox(
            constraints:
                BoxConstraints(maxHeight: MediaQuery.of(context).size.height),
            child: Padding(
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
                      height: 150,
                      width: width * 1,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 32, right: 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 20,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: height * 0.003),
                                isPhoneNumber
                                    ? CustomInput()
                                        .formInputPrefixAndTextPrefixIcon(
                                            height,
                                            width,
                                            phoneNumberToPayController,
                                            Ionicons.call,
                                            'text',
                                            '')
                                    : CustomInput().defaultFormInput(
                                        height,
                                        width,
                                        amountToPayController,
                                        'number',
                                        255),
                              ],
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            SizedBox(
                              width: width * 1,
                              child: ElevatedButton.icon(
                                icon: const SizedBox.shrink(),
                                style: DefaultAppTheme().buttonFormStyle(),
                                label: const Padding(
                                  padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                                  child: Text(
                                    "OK",
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 15),
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    if (isPhoneNumber) {
                                      phoneNumber =
                                          phoneNumberToPayController.text;
                                    } else {
                                      amountToPay = double.parse(
                                          amountToPayController.text);
                                      debitAmount =
                                          paymentDetails!.totalPagar! -
                                              amountToPay;
                                    }
                                  });

                                  Navigator.of(context).pop();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        });
  }

  processPayment() async {
    setState(() {
      paymentProcessLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var userNic = prefs.getString(PreferencesKeys.userNic);
    var agenteMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
    var agenteMunicipioDescription =
        prefs.getString(PreferencesKeys.userMunicipioDescription);
    var agente = prefs.getString(PreferencesKeys.stmUserId);
    var data = <String, dynamic>{};
    data['agent'] = agente;
    data['municipio_id'] = agenteMunicipio;
    data['phone_number'] = '258$phoneNumber';
    data['amount'] = amountToPay.toString();
    data['payment_id'] = paymentDetails!.idPagamento;
    data['amount_owing'] = paymentDetails!.totalPagar;
    data['municipio_description'] = agenteMunicipioDescription;
    data['payment_method'] = widget.paymentInfo['cash_selected']
        ? 'numerario'
        : widget.paymentInfo['wallet_description'];
    print("Send data $data");
    var resp = await GenericRequest().processPayment(data);
    var jsonresp = jsonDecode(resp);
    setState(() {
      var data = <String, dynamic>{};
      data['payment_success'] = jsonresp['paid'];
      data['payment_data'] = paymentDetails;
      data['paid_amount'] = amountToPay;
      data['total_debt'] = jsonresp['debit'];
      data['ref'] = jsonresp['ref'];
      data['nic'] = jsonresp['nic'];
      data['description'] = jsonresp['description'];
      data['municipe_name'] = jsonresp['municipe_name'];
      data['nome_municipio'] = jsonresp['nome_municipio'];
      data['logo'] = jsonresp['logo'];
      data['message'] = jsonresp['message'];
      data['recipt_number'] = jsonresp['recipt_number'];
      data['qr_code_url'] = jsonresp['qr_code_url'];

      if (data['payment_success']) {
        Navigator.of(context).pushNamed('/printer_page', arguments: data);
      } else {
        Navigator.of(context)
            .pushNamed('/payment_confirmation_page', arguments: data);
      }

      paymentProcessLoading = false;
    });
  }
}
