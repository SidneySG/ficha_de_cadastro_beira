
import 'package:flutter/material.dart';

class FormItem {
  final String title;
  final String description;
  final String version;
  final bool isValid;
  final String routeName;
  final IconData icon;
  final bool isLandForm;
  final bool isImmobileValidate;
  final bool isFixedStoreValidate;
  final bool directRedirection;
  
  final Widget? infoContent; 

  FormItem({
    required this.title,
    required this.description,
    required this.version,
    required this.isValid,
    required this.routeName,
    required this.icon,
    this.isLandForm = false,
    this.isImmobileValidate = false,
    this.isFixedStoreValidate = false,
    this.directRedirection = false,
    this.infoContent,
  });
}
