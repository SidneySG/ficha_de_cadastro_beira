// // Ficheiro: matriz_predial_form_page.dart (Refatorado a partir de form.dart)

// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';

// import 'package:chokwe_forms/Models/bairroModel.dart';
// import 'package:chokwe_forms/Models/finalidade.dart';
// // REMOVIDOS imports de localização e mapa desnecessários
// import 'package:chokwe_forms/Pages/forms/matriz_predial/confirmation_page.dart'; // NOVO: Página de Confirmação da Matriz
// import 'package:chokwe_forms/Services/requests/generic.dart';
// import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
// import 'package:chokwe_forms/components/styles/default_app_theme.dart';
// import 'package:chokwe_forms/components/widget/loading_indicator.dart';
// import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
// import 'package:flutter/material.dart';
// import 'package:ionicons/ionicons.dart';
// import 'package:dio/dio.dart';


// class MatrizPredialFormPage extends StatefulWidget {
//   final String solicitationId;
//   final Map<String, dynamic> initialMapData; // Dados do terreno selecionado
  
//   const MatrizPredialFormPage({
//     super.key,
//     required this.solicitationId,
//     required this.initialMapData,
//   });

//   @override
//   State<MatrizPredialFormPage> createState() => _MatrizPredialFormPageState();
// }

// class _MatrizPredialFormPageState extends State<MatrizPredialFormPage>
//     with TickerProviderStateMixin {
  
//   // ... (Outros Controladores de Texto)
//   TextEditingController purposeController = TextEditingController(); // Novo campo

//   // Variáveis de Estado
//   bool loading = false;
  
//   // Variáveis de Mapeamento (Preenchidas automaticamente)
//   late String terrenoId;
//   late String proprietarioNome;
//   late String areaTerreno;
//   late String areaConstruida;
//   late List<List<dynamic>> polygonsData;
  

//   @override
//   void initState() {
//     super.initState();
//     // Inicializa variáveis com os dados do mapa
//     terrenoId = widget.initialMapData['terreno_id'].toString();
//     proprietarioNome = widget.initialMapData['proprietario_nome'] ?? 'N/A';
//     areaTerreno = widget.initialMapData['area_terreno'] ?? '0.00';
//     areaConstruida = widget.initialMapData['area_construida'] ?? '0.00';
//     polygonsData = (widget.initialMapData['polygons_data'] as List).cast<List<dynamic>>();
//   }

//   // Coleta dados do formulário
//   Map<String, dynamic> _collectFormData() {
//     return {
//       'solicitation_id': widget.solicitationId,
//       'terreno_id': terrenoId,
//       'proprietario_nome': proprietarioNome,
//       'area_terreno_mapa': areaTerreno,
//       'area_construida_mapa': areaConstruida,
      
//       // Campos do formulário (Exemplo)
//       'finalidade_uso': purposeController.text, 
//       // ... Adicione mais campos aqui
      
//       // Dados Geométricos para submissão
//       'polygons_data': polygonsData,
//     };
//   }
  
//   // Navegação para a Confirmação
//   void _navigateToConfirmation() async {
//     if (!_validateFormFields()) return;

//     final fullFormData = _collectFormData();

//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => ConfirmationPage( // Adapte a sua ConfirmationPage para Matriz Predial
//           formData: fullFormData,
//           onConfirm: () => Navigator.pop(context, {'action': 'confirm_submit'}),
//           onBack: () => Navigator.pop(context, {'action': 'edit_form'}), 
//         ),
//       ),
//     );
    
//     if (result != null && result is Map<String, dynamic> && result['action'] == 'confirm_submit') {
//       sendFormData();
//     }
//   }

//   // Validação de Campos
//   bool _validateFormFields() {
//     if (purposeController.text.isEmpty) {
//       showSnackBar(CustomSnackBar().errorSnackBar('Por favor, preencha a **Finalidade de Uso**.'));
//       return false;
//     }
//     // Adicione outras validações aqui...
//     return true;
//   }
  
//   // Envio de Dados
//   sendFormData() async {
//     setState(() {
//       loading = true;
//     });

//     try {
//       final fullFormData = _collectFormData();
      
//       // Converte a lista de coordenadas para JSON
//       String polygonsJson = json.encode(fullFormData['polygons_data']);
//       fullFormData.remove('polygons_data');

//       FormData data = FormData.fromMap({
//         ...fullFormData,
//         "polygons_data": polygonsJson,
//         // Geralmente Matriz Predial não tem imagem para submeter, 
//         // mas se precisar de um campo de imagem, adicione-o aqui.
//       });
      
//       var resp = await GenericRequest().sendMatrizPredialData(data); // Adapte a chamada de API
      
//       if (resp == 200) {
//         showSnackBar(CustomSnackBar().successSnackBar("Formulário submetido com sucesso."));
//         // ... Lógica de sucesso (ex: fechar página)
//       } else {
//         throw Exception("Falha na submissão do formulário.");
//       }
//     } catch (e) {
//       showSnackBar(CustomSnackBar().errorSnackBar('Erro ao submeter: $e'));
//     } finally {
//       setState(() {
//         loading = false;
//       });
//     }
//   }

//   showSnackBar(SnackBar snackBar) {
//     ScaffoldMessenger.of(context).showSnackBar(snackBar);
//   }


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: DefaultAppBar.basic(context, "Matriz Predial - Form. Complementar"),
//       body: loading
//           ? Center(child: LoadingIndicator.simpleLoading())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // --- Bloco de Dados do Terreno Selecionado ---
//                   Text("Terreno Selecionado", style: DefaultAppTheme().formInputTextSizedStyle(20.0)),
//                   const SizedBox(height: 10),
//                   Card(
//                     elevation: 2,
//                     child: ListTile(
//                       leading: Icon(Ionicons.home_outline, color: DefaultAppTheme.baseColor),
//                       title: Text("Proprietário: **$proprietarioNome**", style: const TextStyle(fontWeight: FontWeight.bold)),
//                       subtitle: Text("Área: $areaTerreno m² | ID: $terrenoId"),
//                       trailing: IconButton(
//                         icon: const Icon(Ionicons.map_outline),
//                         onPressed: () {
//                           // Opcional: Voltar para a MapSelectionPage
//                           Navigator.pop(context); 
//                         },
//                       ),
//                     ),
//                   ),
//                   const Divider(height: 30),
                  
//                   // --- Bloco de Campos do Formulário ---
//                   Text("Detalhes Adicionais da Matriz", style: DefaultAppTheme().formInputTextSizedStyle(20.0)),
//                   const SizedBox(height: 16),

//                   // Exemplo de Campo
//                   TextFormField(
//                     controller: purposeController,
//                     decoration: InputDecoration(
//                       labelText: 'Finalidade de Uso do Imóvel',
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   // ... Adicione o resto dos campos aqui
                  
//                   // --- Botão de Confirmação Final ---
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       onPressed: _navigateToConfirmation,
//                       icon: Icon(Ionicons.send_outline, color: Colors.white),
//                       label: Text(
//                         "Continuar para Confirmação",
//                         style: TextStyle(color: Colors.white, fontSize: 18),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: DefaultAppTheme.baseColor,
//                         padding: EdgeInsets.symmetric(vertical: 15),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(15),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }