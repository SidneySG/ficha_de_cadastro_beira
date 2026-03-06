import 'dart:async';
import 'dart:convert';

import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/auth.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/divider/custom_devider.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthLoginPage extends StatefulWidget {
  const AuthLoginPage({super.key});

  @override
  State<AuthLoginPage> createState() => _AuthLoginPageState();
}

class _AuthLoginPageState extends State<AuthLoginPage> {
  final formKey = GlobalKey<FormState>();
  TextEditingController userNameController = TextEditingController();
  TextEditingController phoneNumberNameController = TextEditingController();
  bool credentialsError = false;
  bool loading = false;
  double animatedHeight = 0;
  double animatedWidth = 0.6;
  String errorMessage = "";

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(top: 5, left: 10, right: 10),
          child: SingleChildScrollView(
            child: Container(
              decoration: DefaultAppTheme().formContainerStyle(),
              padding: EdgeInsets.only(left: 30, right: 30),
              height: height * 0.95,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(height: height * 0.04),
                        Center(
                          child: Image.asset(
                            'lib/components/assets/icons/login_icon2.png',
                            height: 150,
                          ),
                        ),
                        SizedBox(height: height * 0.06),
                        Center(
                          child: Text(
                            "Entrar",
                            style: DefaultAppTheme().formLoginTitleTextStyle(),
                          ),
                        ),
                        Center(
                          child: AnimatedContainer(
                            // Use the properties stored in the State class.
                            width: width * animatedWidth,
                            height: height * animatedHeight,
                            decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(5)),
                              color: Colors.transparent,
                            ),
                            // Define how long the animation should take.
                            duration: const Duration(seconds: 1),
                            // Provide an optional curve to make the animation feel smoother.
                            curve: Curves.fastOutSlowIn,
                            child: Center(
                                child: Text(
                              errorMessage,
                              style: DefaultAppTheme()
                                  .errorDescriptionSizedTextStyle(12.0),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                        // credentialsError
                        //     ? const Text(
                        //         "Credenciais invalidas",
                        //         style: TextStyle(color: Colors.red),
                        //       )
                        //     : const SizedBox.shrink(),
                        // SizedBox(height: height * 0.04),
                        CustomInput().defaultFormInputLabal('Usuário'),
                        SizedBox(height: height * 0.003),
                        CustomInput().formInputPrefixIcon(
                            height,
                            width,
                            userNameController,
                            Ionicons.person,
                            'text',
                            'Nome de usuário'),
                        SizedBox(height: height * 0.04),
                        CustomInput().defaultFormInputLabal('Senha'),
                        SizedBox(height: height * 0.003),
                        CustomInput().formPassword(
                            height,
                            width,
                            phoneNumberNameController,
                            'text',
                            'Digite a senha'),
                        SizedBox(height: height * 0.03),
                        Center(
                          child: GestureDetector(
                            child: Text(
                              "Dificuldade em entrar?",
                              style: DefaultAppTheme().formInputTextLinkStyle(),
                            ),
                          ),
                        ),
                        SizedBox(height: height * 0.03),
                        CustomDivider().iconDivider(Ionicons.shield_outline),
                        // Divider(),
                        SizedBox(height: height * 0.01),
                        Padding(
                          padding: const EdgeInsets.only(left: 20, right: 10),
                          child: Column(
                            children: [
                              Center(
                                child: Text(
                                  "Aplicativo seguro com criptografia avançada com",
                                  style:
                                      DefaultAppTheme().descriptionTextStyle(),
                                ),
                              ),
                              Center(
                                child: Text(
                                  "autenticação robusta, garantindo a",
                                  style:
                                      DefaultAppTheme().descriptionTextStyle(),
                                ),
                              ),
                              Center(
                                child: Text(
                                  "proteção total dos seus dados.",
                                  style:
                                      DefaultAppTheme().descriptionTextStyle(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: height * 0.05),
                        SizedBox(
                          width: width * 1,
                          child: ElevatedButton.icon(
                            icon: const SizedBox.shrink(),
                            style: DefaultAppTheme().buttonFormStyle(),
                            label: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 10, 20, 10),
                              child: loading
                                  ? LoadingIndicator.simpleLoading()
                                  : const Text(
                                      "Entrar",
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 15),
                                    ),
                            ),
                            onPressed: () {
                              login();
                            },
                          ),
                        ),
                        SizedBox(height: height * 0.03),
                        Center(
                          child: Image.asset(
                            'lib/components/assets/images/powered_by_icon2.png',
                            height: 35,
                          ),
                        ),
                        SizedBox(height: height * 0.01),
                      ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  login() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var resp = await AuthRequest.login(
        userNameController.text, '${phoneNumberNameController.text}');

    var jsondata = jsonDecode(resp);
    if (jsondata['status'] == 200) {
      print("User Information ${jsondata}");
      // prefs.setString(PreferencesKeys.token, jsondata['token']);
      prefs.setString(
          PreferencesKeys.stmUserName, jsondata['municipio_user_name']);
      prefs.setString(PreferencesKeys.userContact, jsondata['phone_number']);
      prefs.setString(PreferencesKeys.userMunicipio, jsondata['municipio']);
      prefs.setString(PreferencesKeys.userMunicipioDescription,
          jsondata['municipio_description']);
      prefs.setString(PreferencesKeys.stmUserId, jsondata['user_id']);
      // prefs.setString(PreferencesKeys.user, jsondata['user_full_name']);
      setState(() {
        credentialsError = false;
        loading = false;
      });
      // redirectToDasboard('');
      redirectToDasboard(jsondata['otp_sended']);
    } else {
      print("Show the error $jsondata");
      setState(() {
        loading = false;
        animatedHeight = 0.04;
        // animatedWidth = 0.7;
        // errorMessage = jsondata['error'];
        credentialsError = true;
      });
      startTimer();
      // rise error
    }
  }

  void startTimer() {
    Timer _timer;
    int _start = 4;
    const oneSec = const Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
            print("Finish timer");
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

  redirectToDasboard(otpSended) {
    // Navigator.of(context).pushNamedAndRemoveUntil('/otp', (route) => false);
    if (otpSended) {
      Navigator.of(context).pushNamedAndRemoveUntil('/otp', (route) => false);
    } else {
      Navigator.of(context)
          .pushNamedAndRemoveUntil('/dashboard', (route) => false);
    }
  }
}
