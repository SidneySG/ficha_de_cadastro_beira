import 'dart:convert';

import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/success_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OtherFormsValidation extends StatefulWidget {
  const OtherFormsValidation({super.key});

  @override
  State<OtherFormsValidation> createState() => _OtherFormsValidationState();
}

class _OtherFormsValidationState extends State<OtherFormsValidation> {
  String fullName = '';
  String userNic = '';
  String message = '';
  bool loading = false;
  bool savedSuccess = false;
  bool savedError = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    processInitData();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, "IPA"),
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
                  child: Padding(
                    padding: EdgeInsets.only(left: 10, right: 10, top: 10),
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
                                message,
                                style: DefaultAppTheme()
                                    .descriptionSizedTextStyle(15.0),
                                textAlign: TextAlign.center,
                              )
                            ],
                          )
                        : savedSuccess
                            ? ConfirmationPageServices().success(
                                height, "Registo efectuado com sucesso")
                            : Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text("Resgistar IPA",
                                          style: DefaultAppTheme()
                                              .formInputTextSizedStyle(18.0)),
                                      SizedBox(
                                        width: width * 0.03,
                                      ),
                                      // InkWell(
                                      //   onTap: () {
                                      //     loading
                                      //         ? const SizedBox()
                                      //         : setState(() {
                                      //             animatedHeight = 0;
                                      //             animatedHeightForm = 0.8;
                                      //             confimationPage = false;
                                      //           });
                                      //   },
                                      //   child: Image.asset(
                                      //     IconApp.editIcon,
                                      //     height: 20,
                                      //   ),
                                      // )
                                    ],
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Munícipe:",
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(fullName,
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
                                        "Nic:",
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                      Text(
                                        userNic,
                                        style:
                                            DefaultAppTheme().titleTextStyle(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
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
                        style: DefaultAppTheme().buttonFormStyle(),
                        label: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                          child: loading
                              ? LoadingIndicator.simpleLoading()
                              : Text(
                                  savedError ? "Voltar" : "Submeter",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 15),
                                ),
                        ),
                        onPressed: () {
                          loading
                              ? const SizedBox.shrink()
                              : savedError
                                  ? setState(() {
                                      savedError = false;
                                      savedSuccess = false;
                                    })
                                  : sendData();
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  processInitData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userNic = prefs.getString(PreferencesKeys.userNic)!;
      fullName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;
    });
  }

  sendData() async {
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
    var resp = await GenericRequest().saveIpa(formData);
    var respJson = jsonDecode(resp);
    if (respJson['saved']) {
      setState(() {
        savedError = false;
        savedSuccess = true;
        loading = false;
      });
    } else {
      setState(() {
        message = respJson['message'];
        savedError = true;
        savedSuccess = false;
        loading = false;
      });
    }
  }
}
