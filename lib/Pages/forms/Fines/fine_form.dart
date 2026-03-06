import 'dart:convert';

import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:chokwe_forms/components/widget/success_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FinesFormPage extends StatefulWidget {
  const FinesFormPage({super.key});

  @override
  State<FinesFormPage> createState() => _FinesFormPageState();
}

class _FinesFormPageState extends State<FinesFormPage> {
  TextEditingController descriptionController = TextEditingController();
  TextEditingController noticeNumberController = TextEditingController();
  TextEditingController articleController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  final formatCurrency = NumberFormat.currency(symbol: "");

  bool savedError = false;
  bool savedSuccess = false;
  bool confimationPage = false;
  bool loading = false;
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
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Número do aviso:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(noticeNumberController.text,
                                        //         style: DefaultAppTheme()
                                        //             .titleTextStyle()),
                                        //   ],
                                        // ),
                                        // SizedBox(
                                        //   height: height * 0.02,
                                        // ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Artigo:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(articleController.text,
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
                                              "Valor:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                                '${formatCurrency.format(double.parse(amountController.text))} MT',
                                                style: DefaultAppTheme()
                                                    .titleTextStyle()),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: height * 0.01),
                                    CustomInput()
                                        .defaultFormInputLabal('Descrição'),
                                    SizedBox(height: height * 0.003),
                                    CustomInput().defaultFormInput(
                                        height,
                                        width,
                                        descriptionController,
                                        'text',
                                        255),
                                    // SizedBox(height: height * 0.01),
                                    // CustomInput().defaultFormInputLabal(
                                    //     'Número do aviso'),
                                    // SizedBox(height: height * 0.003),
                                    // CustomInput().defaultFormInput(
                                    //     height,
                                    //     width,
                                    //     noticeNumberController,
                                    //     'number',
                                    //     255),
                                    SizedBox(height: height * 0.01),
                                    CustomInput()
                                        .defaultFormInputLabal('Artigo'),
                                    SizedBox(height: height * 0.003),
                                    CustomInput().defaultFormInput(height,
                                        width, articleController, 'text', 255),
                                    SizedBox(height: height * 0.01),
                                    CustomInput()
                                        .defaultFormInputLabal('Valor'),
                                    SizedBox(height: height * 0.003),
                                    CustomInput().defaultFormInput(height,
                                        width, amountController, 'number', 255),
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
                                          confimationPage = false;
                                          savedError = false;
                                          savedSuccess = false;
                                        })
                                      : confimationPage
                                          ? sendFormData()
                                          : setState(() {
                                              confimationPage = true;
                                            })
                              : const SizedBox();
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  sendFormData() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var nic = prefs.getString(PreferencesKeys.userNic);
    var agentMunicipio = prefs.getString(PreferencesKeys.userMunicipio);

    var agente = prefs.getString(PreferencesKeys.stmUserId);
    var formData = <String, dynamic>{};
    formData['nic'] = nic;
    formData['municipio_id'] = agentMunicipio;
    formData['user_id'] = agente;
    formData['nr_notice'] = noticeNumberController.text;
    formData['article'] = articleController.text;
    formData['amount'] = amountController.text;
    formData['description'] = descriptionController.text;

    var resp = await GenericRequest().saveFine(formData);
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

  bool validadeFormFields() {
    if (articleController.text.isEmpty ||
        amountController.text.isEmpty ||
        descriptionController.text.isEmpty) {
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
}
