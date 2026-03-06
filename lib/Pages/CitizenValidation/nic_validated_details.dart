import 'package:chokwe_forms/Pages/CitizenValidation/nic_validation_controller.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class NicValidatedDetails extends StatelessWidget {
  final Function redirectToForm;

  const NicValidatedDetails({super.key, required this.redirectToForm});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NicValidationController>(context);
    final width = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 5),
        Center(
          child: Text(
            "Munícipe validado com sucesso!",
            style: DefaultAppTheme().formInputTextSizedStyle(18.0),
          ),
        ),
        const SizedBox(height: 10),
        
        Center(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${controller.nicDescription}', style: const TextStyle(fontWeight: FontWeight.bold)),
                if (controller.foundimovelText > 0)
                  Text('Imóveis encontrados: ${controller.foundimovelText}'),
                if (controller.foundFixedStoreCount > 0)
                  Text('Estabelecimentos encontrados: ${controller.foundFixedStoreCount}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        
        SizedBox(
          width: width * 1,
          child: ElevatedButton.icon(
            icon: const SizedBox.shrink(),
            style: DefaultAppTheme().buttonFormStyle(),
            label: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Text(
                "Prosseguir para o Formulário",
                style: DefaultAppTheme().buttonTextStyle(),
              ),
            ),
            onPressed: () => redirectToForm(),
          ),
        ),
      ],
    );
  }
}
