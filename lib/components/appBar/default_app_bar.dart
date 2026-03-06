import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class DefaultAppBar {
  static basic(context, title) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
            color: DefaultAppTheme.titleTextColor, fontWeight: FontWeight.w400),
      ),
      elevation: 5,
      titleSpacing: 0,
      // iconTheme: IconThemeData(color: Colors.white),
      backgroundColor: DefaultAppTheme.bgColorPages,
      // flexibleSpace: Container(
      //   decoration: BoxDecoration(
      //       gradient: LinearGradient(
      //           begin: Alignment.topLeft,
      //           end: Alignment.bottomRight,
      //           colors: <Color>[
      //         Theme.of(context).primaryColor,
      //         Theme.of(context).colorScheme.secondary,
      //       ])
      //       ),
      // ),
      // actions: [
      //   Container(
      //     margin: const EdgeInsets.only(
      //       // top: 16,
      //       right: 16,
      //     ),
      //     child: Stack(
      //       children: <Widget>[
      //         Icon(
      //           Ionicons.ellipsis_vertical,
      //           color: DefaultAppTheme.titleTextColor,
      //         ),
      //       ],
      //     ),
      //   )
      // ],
    );
  }

  static customBasic(context, title, backurl, url) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
            color: DefaultAppTheme.titleTextColor, fontWeight: FontWeight.w400),
      ),
      elevation: 5,
      titleSpacing: 0,
      // iconTheme: IconThemeData(color: Colors.white),
      backgroundColor: DefaultAppTheme.bgColorPages,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () {
          if (backurl) {
            Navigator.of(context)
                .pushNamedAndRemoveUntil(url, (Route<dynamic> route) => false);
          } else {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  static basicProfile(context, title, suficIcon, route) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
            fontSize: 18,
            color: DefaultAppTheme.titleTextColor,
            fontWeight: FontWeight.w400),
      ),
      titleSpacing: 10,
      leadingWidth: 35,
      elevation: 5,
      automaticallyImplyLeading: false,
      // leading: Icon(
      //   Ionicons.home,
      //   color: DefaultAppTheme.titleTextColor,
      // ),

      // iconTheme: IconThemeData(color: Colors.white),
      backgroundColor: DefaultAppTheme.bgColorPages,
      // flexibleSpace: Container(
      //   decoration: BoxDecoration(
      //       gradient: LinearGradient(
      //           begin: Alignment.topLeft,
      //           end: Alignment.bottomRight,
      //           colors: <Color>[
      //         Theme.of(context).primaryColor,
      //         Theme.of(context).colorScheme.secondary,
      //       ])
      //       ),
      // ),
      actions: [
        Container(
          margin: const EdgeInsets.only(
            // top: 16,
            right: 16,
          ),
          child: Stack(
            children: <Widget>[
              GestureDetector(
                onTap: () => Navigator.of(context).pushNamed(route),
                child: Icon(
                  suficIcon,
                  color: DefaultAppTheme.titleTextColor,
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  static customPrinter(context, title, reloadFunc) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
            color: DefaultAppTheme.titleTextColor, fontWeight: FontWeight.w400),
      ),
      elevation: 5,
      titleSpacing: 0,
      // iconTheme: IconThemeData(color: Colors.white),
      backgroundColor: DefaultAppTheme.bgColorPages,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.black),
          onPressed: () {
            reloadFunc();
          },
        ),
      ]
    );
  }
}
