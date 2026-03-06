import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class CustomWidget {
  Row descriptionReport(String description, String descriptionValue) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          description,
          style: DefaultAppTheme().checkOutTextLabelSizedStyle(14.0),
        ),
        SizedBox(
          width: 5,
        ),
        Flexible(
          child: Text(descriptionValue,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: true,
              style: DefaultAppTheme().checkOutTextLabelSizedStyle(14.0)),
        ),
      ],
    );
  }

  Row descriptionEditReport(String description, String descriptionValue, func,
      bool showInput, controler, width, height, isPhoneNumber) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          description,
          style: DefaultAppTheme().checkOutTextLabelSizedStyle(14.0),
        ),
        Row(
          children: [
            InkWell(
              onTap: () {
                func(width, height, isPhoneNumber);
              },
              child: Icon(
                Icons.edit,
                size: 15,
                color: DefaultAppTheme.iconFieldIconColor,
              ),
            ),
            SizedBox(
              width: 5,
            ),
            Text(descriptionValue,
                style: DefaultAppTheme().checkOutTextLabelSizedStyle(14.0)),
          ],
        ),
      ],
    );
  }

  Row descriptionReportTitle(String description, String descriptionValue) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          description,
          style: DefaultAppTheme().checkOutTextLabelSizedTitleStyle(14.0),
        ),
        Text(descriptionValue,
            style: DefaultAppTheme().checkOutTextLabelSizedTitleStyle(14.0)),
      ],
    );
  }
}
