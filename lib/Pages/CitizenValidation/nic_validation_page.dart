import 'package:chokwe_forms/Pages/CitizenValidation/nic_registration_form.dart';
import 'package:chokwe_forms/Pages/CitizenValidation/nic_validated_details.dart';
import 'package:chokwe_forms/Pages/CitizenValidation/nic_validation_form.dart';
import 'package:chokwe_forms/Pages/CitizenValidation/otp_validation_form.dart';
import 'package:chokwe_forms/Pages/Errors/error_message_display.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';

import 'nic_validation_controller.dart';

class NicValidationPageExtended extends StatelessWidget {
  final BuildContext builderContext;
  final String routeName;
  final bool isImmobileValidate;
  final bool isFixedStoreValidate;
  final bool directRedirection;
  final bool isLandForm;

  const NicValidationPageExtended({
    super.key,
    required this.builderContext,
    required this.routeName,
    required this.isImmobileValidate,
    required this.isFixedStoreValidate,
    required this.directRedirection,
    required this.isLandForm,
  });

  void showSnackBar(SnackBar snackBar) {
    ScaffoldMessenger.of(builderContext).showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final controller = NicValidationController();
        controller.getProvinceAssets(); // Carrega as províncias ao iniciar
        return controller;
      },
      child: Consumer<NicValidationController>(
        builder: (context, controller, child) {
          final height = MediaQuery.of(context).size.height;
          final width = MediaQuery.of(context).size.width;

  
          void redirectToForm() {
            controller.redirectToForm(
              context,
              routeName,
              directRedirection,
              controller.foundimovelText,
              controller.foundFixedStoreCount,
            );
          }

          double animatedHeight;
          if (controller.nicSuccess) {
            animatedHeight = height * 0.50; 
          } else if (controller.animatedResgistrationSize) {
            animatedHeight = height * 0.93; 
          } else if (controller.reduceAnimatedSize) {
            animatedHeight = height * 0.48; 
          } else {
            animatedHeight = height * 0.54; 
          }
          
          if (controller.errorDescription.isNotEmpty && !controller.nicSuccess) {
            animatedHeight += height * 0.08; 
          }

          return Padding(
            padding: MediaQuery.of(context).viewInsets,
            child: SingleChildScrollView(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(11.0),
                    topRight: Radius.circular(11.0),
                  ),
                ),
                child: SingleChildScrollView(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.only(top: 2, left: 16, right: 16),
                    height: animatedHeight,
                    width: width * 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        if (!controller.nicSuccess)
                          Align(
                            alignment: Alignment.topRight,
                            child: SizedBox(
                              width: width * 0.35,
                              child: ElevatedButton.icon(
                                icon: const SizedBox.shrink(),
                                style: DefaultAppTheme().customButtonFormStyle(),
                                label: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: Text(
                                    controller.nicRegistrationControl ? "Verificar" : "Cadastrar",
                                    style: TextStyle(
                                      color: DefaultAppTheme.iconFieldIconColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                onPressed: controller.toggleRegistrationControl,
                              ),
                            ),
                          ),

                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                SizedBox(height: height * 0.008),
                                Center(
                                  child: Image.asset(
                                    'lib/components/assets/icons/registration_icon.png',
                                    height: height * 0.13,
                                  ),
                                ),
                                SizedBox(height: height * 0.02),
                                Center(
                                  child: Text(
                                    "Verificação",
                                    style: DefaultAppTheme().formInputTextSizedStyle(25.0),
                                  ),
                                ),
                                SizedBox(height: height * 0.008),
                                controller.nicRegistrationControl
                                  ? SizedBox(
                                      height: height * 0.004,
                                    )
                                  : SizedBox(
                                      height: height * 0.008,
                                    ),
                              controller.nicRegistrationControl
                                  ? const SizedBox()
                                  : Center(
                                      child: Text(
                                        "Para preenchimento do formulário será necessário",
                                        style: DefaultAppTheme()
                                            .descriptionSizedTextStyle(11.0),
                                      ),
                                    ),
                              controller.nicRegistrationControl
                                  ? const SizedBox()
                                  : Center(
                                      child: Text(
                                        "verificar o Número de Identificação",
                                        style: DefaultAppTheme()
                                            .descriptionSizedTextStyle(11.0),
                                      ),
                                    ),
                              controller.nicRegistrationControl
                                  ? const SizedBox()
                                  : Center(
                                      child: Text(
                                        "Cadastral (NIC) do munícipe.",
                                        style: DefaultAppTheme()
                                            .descriptionSizedTextStyle(11.0),
                                      ),
                                    ),
                                ErrorMessageDisplay(message: controller.errorDescription),
                                
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 500),
                                  transitionBuilder: (Widget child, Animation<double> animation) {
                                    return FadeTransition(opacity: animation, child: child);
                                  },
                                  child: _buildCurrentForm(context, controller, redirectToForm),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrentForm(BuildContext context, NicValidationController controller, Function redirectToForm) {
    if (controller.nicSuccess) {
      return NicValidatedDetails(
        key: const ValueKey('success'),
        redirectToForm: redirectToForm,
      );
    } else if (controller.nicRegistrationControl) {
      return NicRegistrationForm(
        key: const ValueKey('registration'),
        showSnackBar: showSnackBar,
        onRegister: () => controller.registerNic(showSnackBar),
      );
    } else if (controller.validateOtp) {
      return OtpValidationForm(
        key: const ValueKey('otp'),
        onValidateOtp: () => controller.sendTheOTPCdoe(redirectToForm),
      );
    } else {
      return NicValidationForm(
        key: const ValueKey('validation'),
        onValidate: () => controller.sendNicCode(context, isFixedStoreValidate, showSnackBar),
      );
    }
  }
}
