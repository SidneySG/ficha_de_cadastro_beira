import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/dropDown/expanded_section.dart';
import 'package:chokwe_forms/components/widget/dropDown/scroll_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CustomDropDown {
  Expanded defaultDropDown(height, docTypeControllerText, isStrechedDropDown,
      setState, list, groupValue) {
    return Expanded(
        flex: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CustomInput().defaultFormInputLabal('Tipo Doc'),
            SizedBox(height: height * 0.003),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: DefaultAppTheme.bgInputColor,
              ),
              child: Column(
                children: [
                  Container(
                      height: height * 0.060,
                      width: double.infinity,
                      padding: EdgeInsets.only(right: 10),
                      // constraints: BoxConstraints(
                      //     // minHeight: 45,
                      //     // minWidth: double.infinity,
                      //     ),
                      // alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              child: Text(
                                docTypeControllerText,
                              ),
                            ),
                          ),
                          GestureDetector(
                              onTap: () {
                                setState(() {
                                  isStrechedDropDown = !isStrechedDropDown;
                                });
                              },
                              child: Image.asset(
                                isStrechedDropDown
                                    ? IconApp.arrowUpCircle
                                    : IconApp.arrowDownCircle,
                                height: 20,
                              )),
                        ],
                      )),
                  ExpandedSection(
                    expand: isStrechedDropDown,
                    height: 100,
                    child: MyScrollbar(
                      builder: (context, scrollController2) => ListView.builder(
                          padding: EdgeInsets.all(0),
                          controller: scrollController2,
                          shrinkWrap: true,
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            return RadioListTile(
                                title: Text(list.elementAt(index)),
                                value: index,
                                groupValue: groupValue,
                                onChanged: (val) {
                                  setState(() {
                                    groupValue = val!;
                                    docTypeControllerText =
                                        list.elementAt(index);
                                  });
                                });
                          }),
                    ),
                  )
                ],
              ),
            ),
          ],
        ));
  }
}
