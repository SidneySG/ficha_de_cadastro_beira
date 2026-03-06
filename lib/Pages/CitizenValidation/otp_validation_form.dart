import 'package:chokwe_forms/Pages/CitizenValidation/nic_validation_controller.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';


class OtpValidationForm extends StatelessWidget {
  final Function onValidateOtp;

  const OtpValidationForm({super.key, required this.onValidateOtp});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NicValidationController>(context);
    final height = MediaQuery.of(context).size.height;
    // final width = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Código OTP enviado para o número *****${controller.phoneNumberNicController.text.substring(controller.phoneNumberNicController.text.length - 3)}',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        ),
        SizedBox(height: height * 0.02),
        
        Pinput(
          length: 5,
          showCursor: true,
          onCompleted: (pin) {
            controller.otpCodeText = pin.toString();
            if (!controller.loading) {
              onValidateOtp();
            }
          },
        ),
        SizedBox(height: height * 0.02),

        if (controller.loading)
          Center(child: LoadingIndicator.simpleLoading()),
      ],
    );
  }
}
