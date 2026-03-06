import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class VistoriaFormScreen extends StatelessWidget {
  final String terrenoId;

  const VistoriaFormScreen({super.key, required this.terrenoId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vistoria do Terreno $terrenoId'),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Início do Processo de Vistoria',
              style: DefaultAppTheme().descriptionSizedCustomTextStyle(12.0, Colors.teal),
              // Get.textTheme.headlineMedium?.copyWith(color: Colors.teal),
            ),
            const SizedBox(height: 10),
            Text(
              'Preencha os dados abaixo para iniciar a vistoria do terreno $terrenoId.',
              style: DefaultAppTheme().descriptionTextStyle(),
              // Get.textTheme.bodyLarge,
            ),
            const SizedBox(height: 30),

            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Nome do Vistoriador',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Data Prevista',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: () {
                // Get.snackbar('Ação', 'Abrir seletor de data...', snackPosition: SnackPosition.BOTTOM);
              },
            ),
            const SizedBox(height: 20),

            TextFormField(
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Observações Iniciais',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Get.snackbar(
                  //   'Sucesso!',
                  //   'Vistoria para o terreno $terrenoId iniciada com sucesso.',
                  //   snackPosition: SnackPosition.BOTTOM,
                  //   backgroundColor: Colors.green,
                  //   colorText: Colors.white,
                  // );
                  // Get.back(); // Volta para a tela do mapa
                },
                icon: const Icon(Icons.send, color: Colors.white),
                label: const Text(
                  'Confirmar Início da Vistoria',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
