import 'dart:async';
import 'dart:convert';

import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/auth.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OTPPage extends StatefulWidget {
  const OTPPage({super.key});

  @override
  State<OTPPage> createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  final formKey = GlobalKey<FormState>();
  bool loading = false;
  bool resendOtp = true;
  int _start = 60;
  final oneSec = const Duration(seconds: 1);
  Timer? _timer;
  String otpCodeText = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    _timer!.cancel();
    super.dispose();
  }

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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: height * 0.04),
                      Image.asset(
                        'lib/components/assets/icons/login_icon2.png',
                        width: 150,
                        height: 150,
                      ),
                      SizedBox(
                        height: 25,
                      ),
                      Text(
                        "Código OTP",
                        style: DefaultAppTheme().formLoginTitleTextStyle(),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text(
                        "Introduza o código de 5 dígitos enviado por SMS para o seu número de celular!",
                        style:
                            DefaultAppTheme().descriptionSizedTextStyle(14.0),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: 30,
                      ),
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
                          otpCodeText = pin.toString(),
                          print("Finish gete the code"),
                          print(pin),
                          loading ? const SizedBox() : sendTheOTPCdoe(),
                        },
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      SizedBox(
                        width: width * 1,
                        child: ElevatedButton.icon(
                          icon: const SizedBox.shrink(),
                          style: DefaultAppTheme().buttonFormStyle(),
                          label: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                            child: loading
                                ? LoadingIndicator.simpleLoading()
                                : const Text(
                                    "Verificar",
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 15),
                                  ),
                          ),
                          onPressed: () {
                            loading
                                ? const SizedBox()
                                : otpCodeText != ''
                                    ? sendTheOTPCdoe()
                                    : const SizedBox();

                            // login();
                          },
                        ),
                      ),
                      SizedBox(height: height * 0.02),
                      Row(
                        children: [
                          Text(
                            "Não recebeu o código? ",
                            style: DefaultAppTheme()
                                .descriptionSizedTextStyle(13.0),
                          ),
                          GestureDetector(
                            onTap: () {
                              loading
                                  ? const SizedBox()
                                  : resendOtp
                                      ? resendOTP()
                                      : SizedBox();
                            },
                            child: Text(
                              loading
                                  ? 'A enviar'
                                  : resendOtp
                                      ? "Renviar"
                                      : _start.toString(),
                              style: DefaultAppTheme().formInputTextLinkStyle(),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  sendTheOTPCdoe() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var contact = prefs.getString(PreferencesKeys.userContact);
    var data = <String, dynamic>{};
    data['contact'] = contact;
    data['otp_code'] = otpCodeText;
    var resp = await AuthRequest().sendOtpVerification(data);
    var jsonresp = jsonDecode(resp);
    if (jsonresp['valid']) {
      setState(() {
        loading = false;
      });
      redirectToDasboard();
    } else {
      setState(() {
        loading = false;
      });
      var snackBar = CustomSnackBar().errorSnackBar(jsonresp['message']);
      showSnackBar(snackBar);
    }
  }

  resendOTP() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var contact = prefs.getString(PreferencesKeys.userContact);
    var data = <String, dynamic>{};
    data['contact'] = contact;
    var resp = await AuthRequest().reSendOtp(data);
    var jsonresp = jsonDecode(resp);
    if (jsonresp['sended']) {
      startTimer();
    } else {
      var snackBar = CustomSnackBar().errorSnackBar(jsonresp['message']);
      showSnackBar(snackBar);
    }
  }

  void startTimer() {
    setState(() {
      _start = 120;
      resendOtp = false;
    });
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
            print("Finish timer");
            // animatedHeight = 0;
            resendOtp = true;
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  showSnackBar(snackBar) {
    // widget.snakBarKey.currentState!.showSnackBar(snackBar);
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  redirectToDasboard() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/dashboard', (route) => false);
    // Navigator.of(context)
    //     .pushNamedAndRemoveUntil('/payments_dashboard', (route) => false);
  }
}
