import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class ButtonSheetInfo extends StatefulWidget {
  final description;
  const ButtonSheetInfo({super.key, required this.description});

  @override
  State<ButtonSheetInfo> createState() => _ButtonSheetInfoState();
}

class _ButtonSheetInfoState extends State<ButtonSheetInfo> {
  bool containerControl = false;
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
            child: AnimatedContainer(
                duration: const Duration(seconds: 1),
                curve: Curves.fastOutSlowIn,
                padding: EdgeInsets.only(top: 2, left: 5, right: 5),
                height: height * 0.80,
                width: width * 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 32, right: 32),
                      child: Column(
                        children: [
                          SizedBox(
                            height: height * 0.008,
                          ),
                          Center(
                            child: Image.asset(
                              'lib/components/assets/images/law.png',
                              height: height * 0.2,
                            ),
                          ),

                          Center(
                            child: Text(
                              'Decreto 61/2010 de 27 de Dezembro',
                              style: DefaultAppTheme()
                                  .formInputTextSizedStyle(16.0),
                            ),
                          ),
                          SizedBox(
                            height: height * 0.02,
                          ),
                          widget.description,
                          // Center(
                          //   child: Text(
                          //     "verificar o Número de Identificação",
                          //     style: DefaultAppTheme()
                          //         .descriptionSizedTextStyle(11.0),
                          //   ),
                          // ),
                          // Center(
                          //   child: Text(
                          //     " Cadastral (NIC) do munícipe.",
                          //     style: DefaultAppTheme()
                          //         .descriptionSizedTextStyle(11.0),
                          //   ),
                          // ),
                          SizedBox(
                            height: height * 0.008,
                          ),
                          SizedBox(
                            width: width * 1,
                            child: ElevatedButton.icon(
                              icon: const SizedBox.shrink(),
                              style: DefaultAppTheme().buttonFormStyle(),
                              label: Padding(
                                padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                                child: Text(
                                  "Fechar",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 15),
                                ),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                // loading
                                //     ? const SizedBox.shrink()
                                //     : nicSuccess
                                //         ? redirectToForm()
                                //         : nicRegistrationControl
                                //             ? registeerNic()
                                //             : verifyNic();
                                // Navigator.of(context).pop();
                                // Navigator.of(context)
                                //     .pushNamed('/matriz_predial_form');
                              },
                            ),
                          ),
                        ],
                      ),
                    )
                    // CustomDivider().textDivider('OU'),
                    // Center(
                    //   child: Text("Cadastrar"),
                    // ),
                  ],
                ))),
      ),
    );
  }
}
