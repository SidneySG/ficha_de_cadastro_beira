// import 'package:chokwe_forms/Services/constants/base_const.dart';
// import 'package:chokwe_forms/Services/requests/generic.dart';
// import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
// import 'package:chokwe_forms/components/styles/default_app_theme.dart';
// import 'package:chokwe_forms/components/styles/icons.dart';
// import 'package:chokwe_forms/components/widget/custom_input.dart';
// import 'package:chokwe_forms/components/widget/dropDown/expanded_section.dart';
// import 'package:chokwe_forms/components/widget/dropDown/scroll_bar.dart';
// import 'package:chokwe_forms/components/widget/dropDown/select.dart';
// import 'package:chokwe_forms/components/widget/loading_indicator.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:intl/date_symbol_data_local.dart';
// import 'package:intl/intl.dart';
// import 'package:ionicons/ionicons.dart';

// class MatrizPredialForm extends StatefulWidget {
//   const MatrizPredialForm({super.key});

//   @override
//   State<MatrizPredialForm> createState() => _MatrizPredialFormState();
// }

// List<String> _list = ['BI', "Dire", "Outro"];
// List<String> _talaho_area = [
//   'L',
//   "C",
// ];

// List<String> _purpose_roperty = [
//   'Habitacional',
//   "Comercial, Industrial, Pres. Serviços",
//   "Misto",
//   "S/Fins Lucrativas",
// ];

// List<String> _landRegistryOffice = [
//   'Livros',
//   "Folhas",
// ];

// class _MatrizPredialFormState extends State<MatrizPredialForm> {
//   final formKey = GlobalKey<FormState>();
//   TextEditingController firstNameController = TextEditingController();
//   TextEditingController lastNameController = TextEditingController();
//   TextEditingController docNumberController = TextEditingController();
//   TextEditingController otherNamesController = TextEditingController();
//   TextEditingController nuitNumberController = TextEditingController();
//   TextEditingController usufrutarioController = TextEditingController();
//   TextEditingController phoneNumberController = TextEditingController();
//   TextEditingController phoneNumber1Controller = TextEditingController();
//   TextEditingController phoneNumber2Controller = TextEditingController();
//   TextEditingController phoneFixoController = TextEditingController();
//   TextEditingController emailController = TextEditingController();
//   TextEditingController stepHomeController = TextEditingController();
//   TextEditingController homeNumberController = TextEditingController();
//   TextEditingController flatNumberController = TextEditingController();
//   TextEditingController provinceController = TextEditingController();
//   TextEditingController cityController = TextEditingController();
//   TextEditingController streetController = TextEditingController();
//   TextEditingController immobilestreetController = TextEditingController();
//   TextEditingController immobilehomeNumberController = TextEditingController();
//   TextEditingController immobileflatNumberController = TextEditingController();
//   TextEditingController immobilestepHomeController = TextEditingController();
//   TextEditingController immobileArea1Controller = TextEditingController();
//   TextEditingController immobileArea2Controller = TextEditingController();
//   TextEditingController immobileConstrutionYearController =
//       TextEditingController();
//   TextEditingController bairroNumberController = TextEditingController();
//   TextEditingController talhaoNumberController = TextEditingController();
//   TextEditingController quarteiraoNumberController = TextEditingController();
//   TextEditingController immobileDateController = TextEditingController();

//   bool isStrechedDropDown = false;
//   bool isStrechedDropDown1 = false;
//   bool isStrechedDropDown2 = false;
//   bool isStrechedDropDown3 = false;
//   bool isStrechedDropDown4 = false;
//   bool loading = false;
//   int groupValue = 0;
//   int groupValue1 = 0;
//   int groupValue2 = 0;
//   int groupValue3 = 0;
//   String docTypeControllerText = 'BI';
//   String strDateControlerText = '';
//   String talhaoAreaControllerText = 'L';
//   String buildingAreaControllerText = 'L';
//   String purposeRopertyControllerText = 'Habitacional';
//   String landRegistryOfficeRopertyControllerText = 'Livros';
//   int _currentStep = 0;

//   @override
//   void initState() {
//     super.initState();
//     initializeDateFormatting();
//   }

//   @override
//   Widget build(BuildContext context) {
//     double height = MediaQuery.of(context).size.height;
//     double width = MediaQuery.of(context).size.width;
//     return Scaffold(
//       appBar: DefaultAppBar.basic(context, StringsConst.matrizPredialTitle),
//       backgroundColor: DefaultAppTheme.bgColorPages,
//       body: Padding(
//         padding: EdgeInsets.only(top: 35, left: 2, right: 2),
//         child: Column(
//           children: [
//             Container(
//               // padding: EdgeInsets.all(7),
//               height: height * 0.70,
//               decoration: DefaultAppTheme().formContainerStyle(),
//               child: Theme(
//                 data: DefaultAppTheme().steperDefaultTheme(context),
//                 child: Stepper(
//                   controlsBuilder: (context, controller) {
//                     return const SizedBox.shrink();
//                   },
//                   type: StepperType.horizontal,
//                   currentStep: _currentStep,
//                   elevation: 0,
//                   physics: ScrollPhysics(),
//                   // onStepTapped: (step) => {},

//                   // onStepContinue: continued,
//                   // onStepCancel: cancel,
//                   steps: <Step>[
//                     Step(
//                       title: Text(
//                         'Dados do Proprietário',
//                         style: DefaultAppTheme().formInputTextSizedStyle(12.0),
//                       ),
//                       content: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         children: <Widget>[
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('1⁰ Nome'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, firstNameController, 'text')
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Apelido'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, lastNameController, 'text')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: height * 0.01),
//                           CustomInput().defaultFormInputLabal('Outros Nomes'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, otherNamesController, 'text'),
//                           SizedBox(height: height * 0.01),
//                           CustomInput().defaultFormInputLabal('NUIT'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, nuitNumberController, 'number'),
//                           SizedBox(height: height * 0.01),
//                           CustomInput().defaultFormInputLabal('Usufrutuário'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, usufrutarioController, 'text'),
//                           SizedBox(height: height * 0.01),
//                           CustomInput().defaultFormInputLabal('Telemóvel'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, phoneNumberController, 'number'),
//                           SizedBox(height: height * 0.01),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               // Expanded(
//                               //   flex: 2,
//                               //   child: Column(
//                               //     crossAxisAlignment: CrossAxisAlignment.start,
//                               //     mainAxisAlignment: MainAxisAlignment.start,
//                               //     children: [
//                               //       CustomInput()
//                               //           .defaultFormInputLabal('Tipo Doc'),
//                               //       SizedBox(height: height * 0.003),
//                               //       CustomInput().defaultFormInput(height, width,
//                               //           firstNameController, 'text')
//                               //     ],
//                               //   ),
//                               // ),

//                               Expanded(
//                                   flex: 2,
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     mainAxisAlignment: MainAxisAlignment.start,
//                                     children: [
//                                       CustomInput()
//                                           .defaultFormInputLabal('Tipo Doc'),
//                                       SizedBox(height: height * 0.003),
//                                       Container(
//                                         decoration: BoxDecoration(
//                                           borderRadius:
//                                               BorderRadius.circular(10),
//                                           color: DefaultAppTheme.bgInputColor,
//                                         ),
//                                         child: Column(
//                                           children: [
//                                             Container(
//                                                 height: height * 0.060,
//                                                 width: double.infinity,
//                                                 padding:
//                                                     EdgeInsets.only(right: 10),
//                                                 // constraints: BoxConstraints(
//                                                 //     // minHeight: 45,
//                                                 //     // minWidth: double.infinity,
//                                                 //     ),
//                                                 // alignment: Alignment.center,
//                                                 child: Row(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment
//                                                           .spaceBetween,
//                                                   children: [
//                                                     Expanded(
//                                                       child: Padding(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                                 horizontal: 20,
//                                                                 vertical: 10),
//                                                         child: Text(
//                                                           docTypeControllerText,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     GestureDetector(
//                                                         onTap: () {
//                                                           setState(() {
//                                                             isStrechedDropDown =
//                                                                 !isStrechedDropDown;
//                                                           });
//                                                         },
//                                                         child: Image.asset(
//                                                           isStrechedDropDown
//                                                               ? IconApp
//                                                                   .arrowUpCircle
//                                                               : IconApp
//                                                                   .arrowDownCircle,
//                                                           height: 20,
//                                                         )),
//                                                   ],
//                                                 )),
//                                             ExpandedSection(
//                                               expand: isStrechedDropDown,
//                                               height: 100,
//                                               child: MyScrollbar(
//                                                 builder: (context,
//                                                         scrollController2) =>
//                                                     ListView.builder(
//                                                         padding:
//                                                             EdgeInsets.all(0),
//                                                         controller:
//                                                             scrollController2,
//                                                         shrinkWrap: true,
//                                                         itemCount: _list.length,
//                                                         itemBuilder:
//                                                             (context, index) {
//                                                           return RadioListTile(
//                                                               title: Text(_list
//                                                                   .elementAt(
//                                                                       index)),
//                                                               value: index,
//                                                               groupValue:
//                                                                   groupValue,
//                                                               onChanged: (val) {
//                                                                 setState(() {
//                                                                   groupValue =
//                                                                       val!;
//                                                                   docTypeControllerText =
//                                                                       _list.elementAt(
//                                                                           index);
//                                                                 });
//                                                               });
//                                                         }),
//                                               ),
//                                             )
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   )),

//                               // CustomDropDown().defaultDropDown(
//                               //     height,
//                               //     docTypeControllerText,
//                               //     isStrechedDropDown,
//                               //     setState,
//                               //     _list,
//                               //     groupValue),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('N⁰ do Doc'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, docNumberController, 'text')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: height * 0.01),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Telemóvel 1'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().formInputWithStringPrefix(
//                                         height,
//                                         width,
//                                         phoneNumber1Controller,
//                                         'number',
//                                         '+258 ')
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Telemóvel 2'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().formInputWithStringPrefix(
//                                         height,
//                                         width,
//                                         phoneNumber2Controller,
//                                         'number',
//                                         '+258 ')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: height * 0.01),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Tel Fixo'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                       height,
//                                       width,
//                                       phoneFixoController,
//                                       'number',
//                                     )
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('E-mail'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                         height, width, emailController, 'email')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: height * 0.01),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Província'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                       height,
//                                       width,
//                                       provinceController,
//                                       'text',
//                                     )
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Cidade/Vila'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                         height, width, cityController, 'text')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: height * 0.01),
//                           CustomInput().defaultFormInputLabal('Rua/Avenida'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, streetController, 'text'),
//                           SizedBox(height: height * 0.01),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Andar'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                       height,
//                                       width,
//                                       stepHomeController,
//                                       'text',
//                                     )
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput().defaultFormInputLabal(
//                                         'Número da Flat'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, flatNumberController, 'number')
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput().defaultFormInputLabal(
//                                         'Número da Casa'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, homeNumberController, 'number')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       isActive: _currentStep >= 0,
//                       state: _currentStep >= 0
//                           ? StepState.complete
//                           : StepState.disabled,
//                     ),
//                     Step(
//                       title: Text(
//                         'Dados do Imóvel',
//                         style: DefaultAppTheme().formInputTextSizedStyle(12.0),
//                       ),
//                       content: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         children: <Widget>[
//                           //  SizedBox(height: height * 0.02),
//                           // Align(
//                           //     alignment: Alignment.topCenter,
//                           //     child: Text(
//                           //       'Dados do Imóvel',
//                           //       style: DefaultAppTheme().formTitleTextStyle(),
//                           //     )),
//                           // SizedBox(height: height * 0.02),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Bairro'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                       height,
//                                       width,
//                                       bairroNumberController,
//                                       'text',
//                                     )
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Quarteirão'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                         height,
//                                         width,
//                                         quarteiraoNumberController,
//                                         'text')
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput().defaultFormInputLabal(
//                                         'Número do Talhão'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, talhaoNumberController, 'number')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: height * 0.01),
//                           CustomInput().defaultFormInputLabal('Rua/Avenida'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, immobilestreetController, 'text'),
//                           SizedBox(height: height * 0.01),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput()
//                                         .defaultFormInputLabal('Andar'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                       height,
//                                       width,
//                                       immobilestepHomeController,
//                                       'text',
//                                     )
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput().defaultFormInputLabal(
//                                         'Número da Flat'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                         height,
//                                         width,
//                                         immobileflatNumberController,
//                                         'text')
//                                   ],
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 3,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput().defaultFormInputLabal(
//                                         'Número da Casa'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(
//                                         height,
//                                         width,
//                                         immobilehomeNumberController,
//                                         'number')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: height * 0.01),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               // Expanded(
//                               //   flex: 2,
//                               //   child: Column(
//                               //     crossAxisAlignment: CrossAxisAlignment.start,
//                               //     mainAxisAlignment: MainAxisAlignment.start,
//                               //     children: [
//                               //       CustomInput()
//                               //           .defaultFormInputLabal('Tipo Doc'),
//                               //       SizedBox(height: height * 0.003),
//                               //       CustomInput().defaultFormInput(height, width,
//                               //           firstNameController, 'text')
//                               //     ],
//                               //   ),
//                               // ),

//                               Expanded(
//                                   flex: 2,
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     mainAxisAlignment: MainAxisAlignment.start,
//                                     children: [
//                                       CustomInput().defaultFormInputLabal(
//                                           'Área do Talhão'),
//                                       SizedBox(height: height * 0.003),
//                                       Container(
//                                         decoration: BoxDecoration(
//                                           borderRadius:
//                                               BorderRadius.circular(10),
//                                           color: DefaultAppTheme.bgInputColor,
//                                         ),
//                                         child: Column(
//                                           children: [
//                                             Container(
//                                                 height: height * 0.060,
//                                                 width: double.infinity,
//                                                 padding:
//                                                     EdgeInsets.only(right: 10),
//                                                 // constraints: BoxConstraints(
//                                                 //     // minHeight: 45,
//                                                 //     // minWidth: double.infinity,
//                                                 //     ),
//                                                 // alignment: Alignment.center,
//                                                 child: Row(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment
//                                                           .spaceBetween,
//                                                   children: [
//                                                     Expanded(
//                                                       child: Padding(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                                 horizontal: 20,
//                                                                 vertical: 10),
//                                                         child: Text(
//                                                           talhaoAreaControllerText,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     GestureDetector(
//                                                         onTap: () {
//                                                           setState(() {
//                                                             isStrechedDropDown1 =
//                                                                 !isStrechedDropDown1;
//                                                           });
//                                                         },
//                                                         child: Image.asset(
//                                                           isStrechedDropDown1
//                                                               ? IconApp
//                                                                   .arrowUpCircle
//                                                               : IconApp
//                                                                   .arrowDownCircle,
//                                                           height: 20,
//                                                         )),
//                                                   ],
//                                                 )),
//                                             ExpandedSection(
//                                               expand: isStrechedDropDown1,
//                                               height: 100,
//                                               child: MyScrollbar(
//                                                 builder: (context,
//                                                         scrollController2) =>
//                                                     ListView.builder(
//                                                         padding:
//                                                             EdgeInsets.all(0),
//                                                         controller:
//                                                             scrollController2,
//                                                         shrinkWrap: true,
//                                                         itemCount:
//                                                             _talaho_area.length,
//                                                         itemBuilder:
//                                                             (context, index) {
//                                                           return RadioListTile(
//                                                               title: Text(_talaho_area
//                                                                   .elementAt(
//                                                                       index)),
//                                                               value: index,
//                                                               groupValue:
//                                                                   groupValue1,
//                                                               onChanged: (val) {
//                                                                 setState(() {
//                                                                   groupValue1 =
//                                                                       val!;
//                                                                   talhaoAreaControllerText =
//                                                                       _talaho_area
//                                                                           .elementAt(
//                                                                               index);
//                                                                 });
//                                                               });
//                                                         }),
//                                               ),
//                                             )
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   )),

//                               // CustomDropDown().defaultDropDown(
//                               //     height,
//                               //     docTypeControllerText,
//                               //     isStrechedDropDown,
//                               //     setState,
//                               //     _list,
//                               //     groupValue),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput().defaultFormInputLabal('Área'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, immobileArea1Controller, 'text')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),

//                           SizedBox(height: height * 0.01),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               // Expanded(
//                               //   flex: 2,
//                               //   child: Column(
//                               //     crossAxisAlignment: CrossAxisAlignment.start,
//                               //     mainAxisAlignment: MainAxisAlignment.start,
//                               //     children: [
//                               //       CustomInput()
//                               //           .defaultFormInputLabal('Tipo Doc'),
//                               //       SizedBox(height: height * 0.003),
//                               //       CustomInput().defaultFormInput(height, width,
//                               //           firstNameController, 'text')
//                               //     ],
//                               //   ),
//                               // ),

//                               Expanded(
//                                   flex: 2,
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     mainAxisAlignment: MainAxisAlignment.start,
//                                     children: [
//                                       CustomInput().defaultFormInputLabal(
//                                           'Área Construída'),
//                                       SizedBox(height: height * 0.003),
//                                       Container(
//                                         decoration: BoxDecoration(
//                                           borderRadius:
//                                               BorderRadius.circular(10),
//                                           color: DefaultAppTheme.bgInputColor,
//                                         ),
//                                         child: Column(
//                                           children: [
//                                             Container(
//                                                 height: height * 0.060,
//                                                 width: double.infinity,
//                                                 padding:
//                                                     EdgeInsets.only(right: 10),
//                                                 // constraints: BoxConstraints(
//                                                 //     // minHeight: 45,
//                                                 //     // minWidth: double.infinity,
//                                                 //     ),
//                                                 // alignment: Alignment.center,
//                                                 child: Row(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment
//                                                           .spaceBetween,
//                                                   children: [
//                                                     Expanded(
//                                                       child: Padding(
//                                                         padding:
//                                                             const EdgeInsets
//                                                                 .symmetric(
//                                                                 horizontal: 20,
//                                                                 vertical: 10),
//                                                         child: Text(
//                                                           buildingAreaControllerText,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     GestureDetector(
//                                                         onTap: () {
//                                                           setState(() {
//                                                             isStrechedDropDown2 =
//                                                                 !isStrechedDropDown2;
//                                                           });
//                                                         },
//                                                         child: Image.asset(
//                                                           isStrechedDropDown2
//                                                               ? IconApp
//                                                                   .arrowUpCircle
//                                                               : IconApp
//                                                                   .arrowDownCircle,
//                                                           height: 20,
//                                                         )),
//                                                   ],
//                                                 )),
//                                             ExpandedSection(
//                                               expand: isStrechedDropDown2,
//                                               height: 100,
//                                               child: MyScrollbar(
//                                                 builder: (context,
//                                                         scrollController2) =>
//                                                     ListView.builder(
//                                                         padding:
//                                                             EdgeInsets.all(0),
//                                                         controller:
//                                                             scrollController2,
//                                                         shrinkWrap: true,
//                                                         itemCount:
//                                                             _talaho_area.length,
//                                                         itemBuilder:
//                                                             (context, index) {
//                                                           return RadioListTile(
//                                                               title: Text(_talaho_area
//                                                                   .elementAt(
//                                                                       index)),
//                                                               value: index,
//                                                               groupValue:
//                                                                   groupValue2,
//                                                               onChanged: (val) {
//                                                                 setState(() {
//                                                                   groupValue2 =
//                                                                       val!;
//                                                                   buildingAreaControllerText =
//                                                                       _talaho_area
//                                                                           .elementAt(
//                                                                               index);
//                                                                 });
//                                                               });
//                                                         }),
//                                               ),
//                                             )
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   )),

//                               // CustomDropDown().defaultDropDown(
//                               //     height,
//                               //     docTypeControllerText,
//                               //     isStrechedDropDown,
//                               //     setState,
//                               //     _list,
//                               //     groupValue),
//                               SizedBox(
//                                 width: width * 0.02,
//                               ),
//                               Expanded(
//                                 flex: 2,
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   mainAxisAlignment: MainAxisAlignment.start,
//                                   children: [
//                                     CustomInput().defaultFormInputLabal('Área'),
//                                     SizedBox(height: height * 0.003),
//                                     CustomInput().defaultFormInput(height,
//                                         width, immobileArea2Controller, 'text')
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),

//                           SizedBox(height: height * 0.01),
//                           CustomInput()
//                               .defaultFormInputLabal('Ano de Construção '),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(height, width,
//                               immobileConstrutionYearController, 'number'),
//                           SizedBox(height: height * 0.01),

//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.start,
//                             children: [
//                               CustomInput().defaultFormInputLabal(
//                                   'Finalidade do Imóvel'),
//                               SizedBox(height: height * 0.003),
//                               Container(
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(10),
//                                   color: DefaultAppTheme.bgInputColor,
//                                 ),
//                                 child: Column(
//                                   children: [
//                                     Container(
//                                         height: height * 0.060,
//                                         width: double.infinity,
//                                         padding: EdgeInsets.only(right: 10),
//                                         // constraints: BoxConstraints(
//                                         //     // minHeight: 45,
//                                         //     // minWidth: double.infinity,
//                                         //     ),
//                                         // alignment: Alignment.center,
//                                         child: Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Expanded(
//                                               child: Padding(
//                                                 padding:
//                                                     const EdgeInsets.symmetric(
//                                                         horizontal: 20,
//                                                         vertical: 10),
//                                                 child: Text(
//                                                   purposeRopertyControllerText,
//                                                 ),
//                                               ),
//                                             ),
//                                             GestureDetector(
//                                                 onTap: () {
//                                                   setState(() {
//                                                     isStrechedDropDown3 =
//                                                         !isStrechedDropDown3;
//                                                   });
//                                                 },
//                                                 child: Image.asset(
//                                                   isStrechedDropDown3
//                                                       ? IconApp.arrowUpCircle
//                                                       : IconApp.arrowDownCircle,
//                                                   height: 20,
//                                                 )),
//                                           ],
//                                         )),
//                                     ExpandedSection(
//                                       expand: isStrechedDropDown3,
//                                       height: 100,
//                                       child: MyScrollbar(
//                                         builder: (context, scrollController2) =>
//                                             ListView.builder(
//                                                 padding: EdgeInsets.all(0),
//                                                 controller: scrollController2,
//                                                 shrinkWrap: true,
//                                                 itemCount:
//                                                     _purpose_roperty.length,
//                                                 itemBuilder: (context, index) {
//                                                   return RadioListTile(
//                                                       title: Text(
//                                                           _purpose_roperty
//                                                               .elementAt(
//                                                                   index)),
//                                                       value: index,
//                                                       groupValue: groupValue3,
//                                                       onChanged: (val) {
//                                                         setState(() {
//                                                           groupValue3 = val!;
//                                                           purposeRopertyControllerText =
//                                                               _purpose_roperty
//                                                                   .elementAt(
//                                                                       index);
//                                                         });
//                                                       });
//                                                 }),
//                                       ),
//                                     )
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),

//                           SizedBox(height: height * 0.01),
//                           CustomInput().defaultFormInputLabal(
//                               'Data de Atribuição de Talhões'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormDatePiker(
//                               context,
//                               height,
//                               width,
//                               immobileDateController,
//                               strDateControlerText,
//                               setState),
//                           SizedBox(height: height * 0.01),

//                           CustomInput().defaultFormInputLabal('Número do DUAT'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, immobileArea2Controller, 'number'),
//                           SizedBox(height: height * 0.01),

//                           CustomInput().defaultFormInputLabal(
//                               'Formas de Aquisição do Talhão'),
//                           SizedBox(height: height * 0.003),
//                           CustomInput().defaultFormInput(
//                               height, width, immobileArea2Controller, 'text'),
//                           SizedBox(height: height * 0.01),

//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.start,
//                             children: [
//                               CustomInput().defaultFormInputLabal(
//                                   'Conservatória do Registro Predial de '),
//                               SizedBox(height: height * 0.003),
//                               Container(
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(10),
//                                   color: DefaultAppTheme.bgInputColor,
//                                 ),
//                                 child: Column(
//                                   children: [
//                                     Container(
//                                         height: height * 0.060,
//                                         width: double.infinity,
//                                         padding: EdgeInsets.only(right: 10),
//                                         // constraints: BoxConstraints(
//                                         //     // minHeight: 45,
//                                         //     // minWidth: double.infinity,
//                                         //     ),
//                                         // alignment: Alignment.center,
//                                         child: Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Expanded(
//                                               child: Padding(
//                                                 padding:
//                                                     const EdgeInsets.symmetric(
//                                                         horizontal: 20,
//                                                         vertical: 10),
//                                                 child: Text(
//                                                   landRegistryOfficeRopertyControllerText,
//                                                 ),
//                                               ),
//                                             ),
//                                             GestureDetector(
//                                                 onTap: () {
//                                                   setState(() {
//                                                     isStrechedDropDown4 =
//                                                         !isStrechedDropDown4;
//                                                   });
//                                                 },
//                                                 child: Image.asset(
//                                                   isStrechedDropDown4
//                                                       ? IconApp.arrowUpCircle
//                                                       : IconApp.arrowDownCircle,
//                                                   height: 20,
//                                                 )),
//                                           ],
//                                         )),
//                                     ExpandedSection(
//                                       expand: isStrechedDropDown4,
//                                       height: 100,
//                                       child: MyScrollbar(
//                                         builder: (context, scrollController2) =>
//                                             ListView.builder(
//                                                 padding: EdgeInsets.all(0),
//                                                 controller: scrollController2,
//                                                 shrinkWrap: true,
//                                                 itemCount:
//                                                     _landRegistryOffice.length,
//                                                 itemBuilder: (context, index) {
//                                                   return RadioListTile(
//                                                       title: Text(
//                                                           _landRegistryOffice
//                                                               .elementAt(
//                                                                   index)),
//                                                       value: index,
//                                                       groupValue: groupValue3,
//                                                       onChanged: (val) {
//                                                         setState(() {
//                                                           groupValue3 = val!;
//                                                           landRegistryOfficeRopertyControllerText =
//                                                               _landRegistryOffice
//                                                                   .elementAt(
//                                                                       index);
//                                                         });
//                                                       });
//                                                 }),
//                                       ),
//                                     )
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       isActive: _currentStep >= 0,
//                       state: _currentStep >= 1
//                           ? StepState.complete
//                           : StepState.disabled,
//                     ),
//                   ],
//                 ),
//               ),
//               // child: ,
//             ),
//             SizedBox(height: height * 0.02),
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(
//                   width: width * 0.43,
//                   child: ElevatedButton.icon(
//                     icon: const SizedBox.shrink(),
//                     style: DefaultAppTheme().buttonFormStyle(),
//                     label: Padding(
//                       padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
//                       child: loading
//                           ? LoadingIndicator.simpleLoading()
//                           : Text(
//                               _currentStep >= 1 ? "Submeter" : "Proximo",
//                               style: const TextStyle(
//                                   color: Colors.white, fontSize: 15),
//                             ),
//                     ),
//                     onPressed: () {
//                       _currentStep >= 1
//                           ? loading
//                               ? SizedBox.shrink()
//                               : saveForm()
//                           : continued();
//                     },
//                   ),
//                 ),
//                 SizedBox(
//                   width: width * 0.05,
//                 ),
//                 SizedBox(
//                   width: width * 0.43,
//                   child: ElevatedButton.icon(
//                     icon: const SizedBox.shrink(),
//                     style: DefaultAppTheme().buttonFormStyle(),
//                     label: Padding(
//                       padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
//                       child: loading
//                           ? LoadingIndicator.simpleLoading()
//                           : const Text(
//                               "Voltar",
//                               style:
//                                   TextStyle(color: Colors.white, fontSize: 15),
//                             ),
//                     ),
//                     onPressed: () {
//                       // loading ? SizedBox.shrink() : saveForm();
//                       cancel();
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   saveForm() async {
//     setState(() {
//       loading = true;
//     });
//     var formData = <String, dynamic>{};
//     formData['first_name'] = firstNameController.text;
//     formData['last_name'] = lastNameController.text;
//     formData['other_names'] = otherNamesController.text;
//     formData['nuit'] = nuitNumberController.text;
//     formData['usufrutuario'] = usufrutarioController.text;
//     formData['phone_number'] = phoneNumberController.text;
//     formData['phone_number1'] = phoneNumber1Controller.text;
//     formData['city'] = cityController.text;
//     formData['phone_number2'] = phoneNumber2Controller.text;
//     formData['tel_fixo'] = phoneFixoController.text;
//     formData['doc_type'] = docTypeControllerText;
//     formData['doc_number'] = docNumberController.text;
//     formData['email'] = emailController.text;
//     formData['step_home'] = stepHomeController.text;
//     formData['block'] = bairroNumberController.text;
//     formData['home_number'] = homeNumberController.text;
//     formData['flat_number'] = flatNumberController.text;
//     formData['province'] = provinceController.text;
//     formData['doc_number'] = docNumberController.text;
//     formData['street'] = streetController.text;
//     formData['immobile_street'] = immobilestreetController.text;
//     formData['immobile_home_number'] = immobilehomeNumberController.text;
//     formData['immobile_flat_number'] = immobileflatNumberController.text;
//     formData['immobile_step_home'] = immobilestepHomeController.text;
//     formData['immobile_step_home'] = immobilestepHomeController.text;
//     formData['immobile_area_1'] = immobileArea1Controller.text;
//     formData['immobile_area_2'] = immobileArea2Controller.text;
//     formData['immobile_construction_year'] =
//         immobileConstrutionYearController.text;
//     formData['date_of_plot_allocation'] = strDateControlerText;

//     var resp = await GenericRequest().saveMatrizPredial(formData);
//     print("Done Save Form $resp");
//     setState(() {
//       loading = false;
//     });
//   }

//   tapped(int step) {
//     setState(() => _currentStep = step);
//   }

//   continued() {
//     print("Go next form $_currentStep");
//     _currentStep < 2 ? setState(() => _currentStep += 1) : null;
//   }

//   cancel() {
//     print("Go next form $_currentStep");
//     _currentStep > 0 ? setState(() => _currentStep -= 1) : null;
//   }
// }
