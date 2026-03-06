import 'package:chokwe_forms/Pages/CitizenValidation/nic_validation_controller.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';

class NicValidationForm extends StatelessWidget {
  final Function onValidate;

  const NicValidationForm({super.key, required this.onValidate});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NicValidationController>(context);
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CustomInput().defaultFormInputLabal('NIC'),
        // SizedBox(height: height * 0.003),
        // CustomInput().formInputPrefixIcon(
        //     height,
        //     width,
        //     controller.memberNicController,
        //     Ionicons.id_card,
        //     'text',
        //     'Número de Identificação Cadastral'),
        // SizedBox(height: height * 0.01),

        CustomInput().defaultFormInputLabal('Celular/NIC/NUIT'),
        SizedBox(height: height * 0.003),
        CustomInput().formInputIcon(
            height,
            width,
            controller.phoneNumberNicController,
            Ionicons.person,
            'number',
            'Número de identificação'),
        SizedBox(height: height * 0.02),

        SizedBox(
          width: width * 1,
          child: ElevatedButton.icon(
            icon: const SizedBox.shrink(),
            style: DefaultAppTheme().buttonFormStyle(),
            label: Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: controller.loading
                  ? LoadingIndicator.simpleLoading()
                  : Text(
                      "Verificar",
                      style: DefaultAppTheme().buttonTextStyle(),
                    ),
            ),
            onPressed: controller.loading ? null : () => onValidate(),
          ),
        ),
      ],
    );
  }
}
