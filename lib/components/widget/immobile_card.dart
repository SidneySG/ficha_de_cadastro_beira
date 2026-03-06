import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class CustomCard {
  immobileCard(height, title, date) {
    return Column(
      children: [
        Container(
            height: height * 0.1,
            decoration: DefaultAppTheme().immobileBoxStyle(),
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 15.0, vertical: 6.0),
              leading: Container(
                padding: EdgeInsets.only(right: 12.0),
                decoration: BoxDecoration(
                    border: Border(
                        right: BorderSide(width: 1.0, color: Colors.white24))),
                child: Icon(Ionicons.home_outline, color: Colors.white),
              ),
              title: Text(
                title,
                style: DefaultAppTheme().descriptionSizedTextWhiteStyle(15.0),
              ),
              // subtitle: Text("Intermediate", style: TextStyle(color: Colors.white)),

              subtitle: Row(
                children: <Widget>[
                  Icon(
                    Ionicons.calendar_clear_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                  Text(' $date',
                      style: DefaultAppTheme()
                          .descriptionSizedTextWhiteStyle(13.0))
                ],
              ),
              trailing: Icon(Ionicons.arrow_forward_circle_outline,
                  color: Colors.white),
            )),
        SizedBox(
          height: height * 0.01,
        ),
      ],
    );
  }

  fixedStoreCard(height, title, date) {
    return Column(
      children: [
        Container(
            height: height * 0.1,
            decoration: DefaultAppTheme().immobileBoxStyle(),
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 15.0, vertical: 6.0),
              leading: Container(
                padding: EdgeInsets.only(right: 12.0),
                decoration: BoxDecoration(
                    border: Border(
                        right: BorderSide(width: 1.0, color: Colors.white24))),
                child: Icon(Ionicons.storefront_outline, color: Colors.white),
              ),
              title: Text(
                title,
                style: DefaultAppTheme().descriptionSizedTextWhiteStyle(15.0),
              ),
              // subtitle: Text("Intermediate", style: TextStyle(color: Colors.white)),

              subtitle: Row(
                children: <Widget>[
                  Icon(
                    Ionicons.location_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(' $date',
                        style: DefaultAppTheme()
                            .descriptionSizedTextWhiteStyle(12.5)),
                  )
                ],
              ),
              trailing: Icon(Ionicons.arrow_forward_circle_outline,
                  color: Colors.white),
            )),
        SizedBox(
          height: height * 0.01,
        ),
      ],
    );
  }

  landSolicitations(height, title, date) {
    return Column(
      children: [
        Container(
            height: height * 0.1,
            decoration: DefaultAppTheme().immobileBoxStyle(),
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 15.0, vertical: 6.0),
              leading: Container(
                padding: EdgeInsets.only(right: 12.0),
                decoration: BoxDecoration(
                    border: Border(
                        right: BorderSide(width: 1.0, color: Colors.white24))),
                child: Icon(Ionicons.receipt_outline, color: Colors.white),
              ),
              title: Text(
                title,
                style: DefaultAppTheme().descriptionSizedTextWhiteStyle(15.0),
              ),
              // subtitle: Text("Intermediate", style: TextStyle(color: Colors.white)),

              subtitle: Row(
                children: <Widget>[
                  Icon(
                    Ionicons.location_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(' $date',
                        style: DefaultAppTheme()
                            .descriptionSizedTextWhiteStyle(12.5)),
                  )
                ],
              ),
              trailing: Icon(Ionicons.arrow_forward_circle_outline,
                  color: Colors.white),
            )),
        SizedBox(
          height: height * 0.01,
        ),
      ],
    );
  }

  newRecordCard(height, title, date) {
    return Column(
      children: [
        Container(
            height: height * 0.1,
            decoration: DefaultAppTheme().immobileBoxStyle(),
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
              leading: Container(
                padding: EdgeInsets.only(right: 12.0),
                decoration: BoxDecoration(
                    border: Border(
                        right: BorderSide(width: 1.0, color: Colors.white24))),
                child: Icon(Ionicons.add_circle_outline, color: Colors.white),
              ),
              title: Text(
                title,
                style: DefaultAppTheme().descriptionSizedTextWhiteStyle(15.0),
              ),
              // subtitle: Text("Intermediate", style: TextStyle(color: Colors.white)),

              // subtitle: Row(
              //   children: <Widget>[
              //     Icon(
              //       Ionicons.calendar_clear_outline,
              //       color: Colors.white,
              //       size: 20,
              //     ),
              //     Text(' $date',
              //         style: DefaultAppTheme()
              //             .descriptionSizedTextWhiteStyle(13.0))
              //   ],
              // ),
              trailing: Icon(Ionicons.arrow_forward_circle_outline,
                  color: Colors.white),
            )),
        SizedBox(
          height: height * 0.01,
        ),
      ],
    );
  }

  taxPaymentCard(height, title, amount, ref) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(10.0),
          height: 130,
          decoration: DefaultAppTheme().paymentsBoxStyle(),
          child: Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Ionicons.clipboard_outline,
                      size: 20,
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Descrição",
                          style:
                              DefaultAppTheme().formTextLabelSizedStyle(13.0),
                        ),
                        Text(
                          title,
                          style:
                              DefaultAppTheme().customTitleTextSizedStyle(14.0),
                        )
                      ],
                    )
                  ],
                ),
                SizedBox(
                  height: 25,
                ),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Ionicons.cash_outline,
                            size: 20,
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Valor a pagar",
                                style: DefaultAppTheme()
                                    .formTextLabelSizedStyle(12.0),
                              ),
                              Text(
                                amount,
                                style: DefaultAppTheme()
                                    .customTitleTextSizedStyle(14.0),
                              )
                            ],
                          )
                        ],
                      ),
                    ),
                    // SizedBox(
                    //   width: 120,
                    // ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Ionicons.pricetag_outline,
                          size: 20,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Referência",
                              style: DefaultAppTheme()
                                  .formTextLabelSizedStyle(12.0),
                            ),
                            Text(ref,
                                style: DefaultAppTheme()
                                    .customTitleTextSizedStyle(14.0))
                          ],
                        )
                      ],
                    )
                  ],
                )
              ],
            ),
          ),

          // child: ListTile(
          //   contentPadding:
          //       EdgeInsets.symmetric(horizontal: 15.0, vertical: 6.0),
          //   leading: Container(
          //     padding: EdgeInsets.only(right: 12.0),
          //     decoration: BoxDecoration(
          //         border: Border(
          //             right: BorderSide(width: 1.0, color: Colors.white24))),
          //     child: Icon(Ionicons.receipt_outline, color: Colors.white),
          //   ),
          //   title: Text(
          //     title,
          //     style: DefaultAppTheme().descriptionSizedTextWhiteStyle(15.0),
          //   ),
          //   // subtitle: Text("Intermediate", style: TextStyle(color: Colors.white)),

          //   subtitle: Row(
          //     children: <Widget>[
          //       Icon(
          //         Ionicons.location_outline,
          //         color: Colors.white,
          //         size: 18,
          //       ),
          //       Padding(
          //         padding: const EdgeInsets.only(top: 3),
          //         child: Text(' $date',
          //             style: DefaultAppTheme()
          //                 .descriptionSizedTextWhiteStyle(12.5)),
          //       )
          //     ],
          //   ),
          //   trailing: Icon(Ionicons.arrow_forward_circle_outline,
          //       color: Colors.white),
          // )
        ),
        SizedBox(
          height: height * 0.01,
        ),
      ],
    );
  }
}
