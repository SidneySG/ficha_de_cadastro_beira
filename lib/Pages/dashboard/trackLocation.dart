
// import 'package:flutter/material.dart';

// class TrackLocationScreen extends StatefulWidget {
//   const TrackLocationScreen({super.key});

//   @override
//   State<TrackLocationScreen> createState() => _TrackLocationScreenState();
// }

// class _TrackLocationScreenState extends State<TrackLocationScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//                 padding: MediaQuery.of(context).viewInsets,
//                 child: SingleChildScrollView(
//                   child: Container(
//                     padding: EdgeInsets.only(top: 2, left: 5, right: 5),
//                     decoration: const BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.only(
//                             topLeft: Radius.circular(11.0),
//                             topRight: Radius.circular(11.0))),
//                     height: MediaQuery.of(context).size.height * 0.54,
//                     child: SingleChildScrollView(
//                       child: Padding(
//                         padding: EdgeInsets.only(left: 42, right: 42),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           mainAxisAlignment: MainAxisAlignment.start,
//                           children: [
//                             SizedBox(
//                               height:
//                                   MediaQuery.of(context).size.height * 0.009,
//                             ),
//                             Container(
//                               padding: const EdgeInsets.all(8.0),
//                               decoration: DefaultAppTheme()
//                                   .infoDescriptionContainerStyle(),
//                               child: Center(
//                                 child: Text(
//                                   "Faça o carregamento da área do terreno, se posicionando em cada lado e carregando as coordenadas.",
//                                   style: DefaultAppTheme()
//                                       .descriptionSizedTextStyleBlack(12.0),
//                                   textAlign: TextAlign.center,
//                                 ),
//                               ),
//                             ),
//                             SizedBox(
//                               height: MediaQuery.of(context).size.height * 0.09,
//                             ),
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(8.0),
//                                   decoration: DefaultAppTheme()
//                                       .infoDescriptionContainerStyle(),
//                                   child: Center(
//                                     child: Icon(Ionicons.location),
//                                   ),
//                                 ),
//                                 // ListView.builder(
//                                 //   itemCount: trackLocationWidgetList.length,
//                                 //   itemBuilder: (_, index) =>
//                                 //       trackLocationWidgetList[index],
//                                 // ),
//                                 for (var item in trackLocationWidgetList)
//                                   Center(
//                                     child: item,
//                                   ),
//                                 SizedBox(
//                                   width:
//                                       MediaQuery.of(context).size.width * 0.009,
//                                 ),
//                                 InkWell(
//                                   onTap: () => addDataLoacationTrack(),
//                                   child: Container(
//                                     padding: const EdgeInsets.all(8.0),
//                                     decoration: DefaultAppTheme()
//                                         .infoDescriptionContainerStyle(),
//                                     child: Center(
//                                       child: Icon(Ionicons.add),
//                                     ),
//                                   ),
//                                 )
//                               ],
//                             )
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//   }
// }