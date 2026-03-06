import 'dart:convert';

import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/nic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentsValidationsPage extends StatefulWidget {
  const PaymentsValidationsPage({super.key});

  @override
  State<PaymentsValidationsPage> createState() =>
      _PaymentsValidationsPageState();
}

class _PaymentsValidationsPageState extends State<PaymentsValidationsPage> {
  TextEditingController phoneNumberNicController = TextEditingController();

  bool loading = false;
  bool errorField = false;
  bool contactFounded = false;
  String nicDescription = '';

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
              height: contactFounded ? 150 : 200,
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
                    contactFounded
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$nicDescription',
                                style: DefaultAppTheme().formTitleTextStyle(),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomInput().defaultFormInputLabal(
                                  'Digite o número de celular'),
                              SizedBox(height: height * 0.003),
                              CustomInput().formInputPrefixAndTextPrefixIcon(
                                  height,
                                  width,
                                  phoneNumberNicController,
                                  Ionicons.call,
                                  'number',
                                  ''),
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
                        label: Padding(
                          padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                          child: loading
                              ? LoadingIndicator.simpleLoading()
                              : Text(
                                  contactFounded ? "Listar Taxas" : "Verificar",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 15),
                                ),
                        ),
                        onPressed: () {
                          loading
                              ? const SizedBox.shrink()
                              : contactFounded
                                  ? redirect()
                                  : veriFyPhoneNumber();

                          // Navigator.of(context).pop();
                          // Navigator.of(context)
                          //     .pushNamed('/matriz_predial_form');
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
    );
  }

  veriFyPhoneNumber() async {
    if (phoneNumberNicController.text.isEmpty) {
      setState(() {
        errorField = false;
      });
    } else {
      setState(() {
        loading = true;
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var agenteMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
      var resp = await NicRequests().verify(
          '', '258${phoneNumberNicController.text}', agenteMunicipio, false);
      var jsonresp = jsonDecode(resp);
      print("The nic details $jsonresp");
      await SystemServices().saveNicInPreferences(jsonresp['nic'].toString(),
          jsonresp['full_name'], phoneNumberNicController.text);
      setState(() {
        nicDescription = jsonresp['full_name'];
        contactFounded = true;
        loading = false;
      });
    }
  }

  redirect() {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/payment_validat');
  }
}
