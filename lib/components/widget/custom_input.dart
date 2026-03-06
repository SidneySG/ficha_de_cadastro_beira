import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';

class CustomInput {
  // Intl.defaultLocale = 'pt_BR';
  Container defaultFormInput(height, width, controller, inputType, maxLength) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        maxLength: maxLength,
        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'emaul'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        // validator: (value) => FormValidators().validateEmail(value),
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: '',
          // prefixIcon: Icon(
          //   Ionicons.mail_outline,
          //   size: 20,
          //   // color: ThemeHelper().blueDarkColor,
          // ),
          contentPadding: const EdgeInsets.only(left: 10.0),
          // hintText: 'Apelido',
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }

  Container formInputPrefixIcon(
      height, width, controller, icon, inputType, placeholder) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'emaul'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        validator: (value) {
          if (value!.isEmpty) {
            return "Campo obrigatorio!";
          }
        },
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(
            icon,
            size: 20,
            color: DefaultAppTheme.iconFieldIconColor,
          ),
          contentPadding: const EdgeInsets.only(left: 10.0, top: 14),
          hintText: placeholder,
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }

  Container formInputWithPlaceholder(
      height, width, controller, inputType, placeholder) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'emaul'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        validator: (value) {
          if (value!.isEmpty) {
            return "Campo obrigatorio!";
          }
        },
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.only(left: 10.0, top: 5),
          hintText: placeholder,
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }


  Container formInputIcon(
      height, width, controller, icon, inputType, placeholder) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'emaul'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        // validator: (value) => FormValidators().validateEmail(value),
        decoration: InputDecoration(
          border: InputBorder.none,
         
          prefixIcon: Icon(
            icon,
            size: 20,
            color: DefaultAppTheme.iconFieldIconColor,
          ),
          contentPadding: const EdgeInsets.only(left: 10.0, top: 14),
          hintText: placeholder,
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }

  Container formInputPrefixAndTextPrefixIcon(
      height, width, controller, icon, inputType, placeholder) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'emaul'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        // validator: (value) => FormValidators().validateEmail(value),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefix: const Text('+258 '),
          prefixIcon: Icon(
            icon,
            size: 20,
            color: DefaultAppTheme.iconFieldIconColor,
          ),
          contentPadding: const EdgeInsets.only(left: 10.0, top: 14),
          hintText: placeholder,
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }

  Container formInputPrefixAndTextPrefixIconSized(
      height, width, controller, icon, inputType, placeholder) {
    return Container(
      height: height * 0.06,
      width: width * 0.9,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'emaul'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        // validator: (value) => FormValidators().validateEmail(value),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefix: const Text('+258 '),
          prefixIcon: Icon(
            icon,
            size: 20,
            color: DefaultAppTheme.iconFieldIconColor,
          ),
          contentPadding: const EdgeInsets.only(left: 10.0, top: 14),
          hintText: placeholder,
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }

  Container defaultFormDatePiker(
      context, height, width, controller, strDate, setState) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        // style: DefaultAppTheme().formInputTextStyle(),
        controller: controller,
        // initialValue: controller.text,
        // decoration: InputDecoration(
        //   hintText: "Ex. Insert your dob",
        // ),\
        showCursor: false,
        onTap: () async {
          DateTime? date = DateTime(1900);
          FocusScope.of(context).requestFocus(new FocusNode());

          date = await showDatePicker(
              context: context,
              // builder: (BuildContext context, Widget child){

              // },
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100));
          // Intl.systemLocale = 'pt_PT';
          if (date != null) {
            controller.text = DateFormat('MMM d, yyyy').format(date!);
            strDate.text = DateFormat('yyyy-MM-dd').format(date!);
          }
        },
        decoration: InputDecoration(
          border: InputBorder.none,
          suffixIcon: Icon(
            Ionicons.calendar,
            size: 20,
            color: DefaultAppTheme.iconFieldIconColor,
          ),
          contentPadding: const EdgeInsets.only(left: 10, top: 10),
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
        // decoration: InputDecoration(
        //   border: InputBorder.none,
        //   // prefixIcon: Icon(
        //   //   Ionicons.mail_outline,
        //   //   size: 20,
        //   //   // color: ThemeHelper().blueDarkColor,
        //   // ),
        //   suffixIcon: Icon(
        //     Ionicons.calendar_outline,
        //     size: 20,
        //   ),
        //   contentPadding: const EdgeInsets.only(left: 10.0),
        //   // hintText: 'Apelido',
        //   hintStyle: DefaultAppTheme().formInputTextStyle(),
        // ),
      ),
    );
  }

  Container formInputWithStringPrefix(
      height, width, controller, inputType, textPrefix) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'emaul'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        // validator: (value) => FormValidators().validateEmail(value),

        decoration: InputDecoration(
          border: InputBorder.none,
          // prefixIcon: Padding(padding: EdgeInsets.all(15), child: Text('+258')),
          prefix: Text('  $textPrefix'),
          contentPadding: const EdgeInsets.only(left: 10.0),
          // hintText: 'Apelido',
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }

  Container formPassword(height, width, controller, inputType, textPrefix) {
    return Container(
      height: height * 0.06,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: DefaultAppTheme.bgInputColor,
      ),
      child: TextFormField(
        obscureText: true,
        style: DefaultAppTheme().formInputTextStyle(),

        keyboardType: inputType == 'text'
            ? TextInputType.text
            : inputType == 'number'
                ? TextInputType.number
                : inputType == 'email'
                    ? TextInputType.emailAddress
                    : TextInputType.text,
        controller: controller,
        // validator: (value) => FormValidators().validateEmail(value),

        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(
            Ionicons.lock_closed,
            size: 20,
            color: DefaultAppTheme.iconFieldIconColor,
          ),
          // prefixIcon: Padding(padding: EdgeInsets.all(15), child: Text('+258')),
          // prefix: Text('  $textPrefix'),
          contentPadding: const EdgeInsets.only(left: 10, top: 15),
          hintText: textPrefix,
          hintStyle: DefaultAppTheme().formInputTextStyle(),
        ),
      ),
    );
  }

  Padding defaultFormInputLabal(title) {
    return Padding(
      padding: const EdgeInsets.only(left: 5.0),
      child: Text(
        title,
        style: DefaultAppTheme().formTextLabelStyle(),
      ),
    );
  }

  ConstrainedBox checkoutEditInput(controller) {
    return ConstrainedBox(
      constraints: BoxConstraints.tight(const Size(80, 10)),
      child: TextFormField(
        style: DefaultAppTheme().formInputTextStyle(),
        decoration: InputDecoration(
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: DefaultAppTheme.baseColor))),
        controller: controller,
      ),
    );
  }
}
