import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Pages/CitizenValidation/nic_validation_controller.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/dropDown/CustomSelectScrollbar.dart';
import 'package:chokwe_forms/components/widget/dropDown/expanded_section.dart';
import 'package:chokwe_forms/components/widget/dropDown/scroll_bar.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';

class NicRegistrationForm extends StatelessWidget {
  final Function showSnackBar;
  final Function onRegister;

  const NicRegistrationForm({
    super.key,
    required this.showSnackBar,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<NicValidationController>(context);
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            "Cadastro de NIC",
            style: DefaultAppTheme().formInputTextSizedStyle(22.0),
          ),
        ),
        SizedBox(height: height * 0.02),

        Center(
          child: ToggleButtons(
            direction: Axis.horizontal,
            onPressed: (int index) {
              controller.toggleAccountType(index);
            },
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            selectedBorderColor: DefaultAppTheme.baseColor,
            selectedColor: Colors.white,
            fillColor: DefaultAppTheme.baseColor,
            color: DefaultAppTheme.baseColor,
            constraints: BoxConstraints(
              minHeight: height * 0.04,
              minWidth: width * 0.35,
            ),
            isSelected: controller.selectedAccountType,
            children: [
              Text('Normal'),
              Text('Jurídico'),
            ],
          ),
        ),
        SizedBox(height: height * 0.02),

        if (controller.isLegalAccount)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomInput().defaultFormInputLabal('Nome da Empresa'),
              SizedBox(height: height * 0.003),
              CustomInput().formInputPrefixIcon(
                  height,
                  width,
                  controller.companyNameNicController,
                  Ionicons.business,
                  'text',
                  'Nome da Empresa'),
              SizedBox(height: height * 0.01),
            ],
          ),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomInput().defaultFormInputLabal(controller.isLegalAccount ? 'Nome do Proprietário' : 'Primeiro Nome'),
                  SizedBox(height: height * 0.003),
                  CustomInput().formInputPrefixIcon(
                      height,
                      width,
                      controller.firstNameNicController,
                      Ionicons.person,
                      'text',
                      ''),
                ],
              ),
            ),
            SizedBox(width: width * 0.02),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomInput().defaultFormInputLabal(
                      controller.isLegalAccount ? 'Apelido do Proprietário' : 'Apelido'),
                  SizedBox(height: height * 0.003),
                  CustomInput().formInputPrefixIcon(
                      height,
                      width,
                      controller.lastNameNicController,
                      Ionicons.person,
                      'text',
                      ''),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: height * 0.01),

        CustomInput().defaultFormInputLabal('Celular'),
        SizedBox(height: height * 0.003),
        CustomInput().formInputPrefixAndTextPrefixIcon(
            height,
            width,
            controller.phoneNumberNicController,
            Ionicons.phone_portrait_outline,
            'number',
            'Número de Celular'),
        SizedBox(height: height * 0.01),

        CustomInput().defaultFormInputLabal('Celular (Opcional)'),
        SizedBox(height: height * 0.003),
        CustomInput().formInputIcon(
            height,
            width,
            controller.phoneNumberOptionalController,
            Ionicons.phone_portrait_outline,
            'number',
            'Celular (Opcional)'),
        SizedBox(height: height * 0.01),

        CustomInput().defaultFormInputLabal('Tell Fixo'),
        SizedBox(height: height * 0.003),
        CustomInput().formInputIcon(
            height,
            width,
            controller.fixedCellPhoneController,
            Ionicons.call,
            'number',
            'Telefone fixo'),
        SizedBox(height: height * 0.02),

        Text(
          "Localização",
          style: DefaultAppTheme().formInputTextSizedStyle(18.0),
        ),
        SizedBox(height: height * 0.01),

       Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomInput().defaultFormInputLabal(
                controller.provinceLoading ? 'Carregando província...' : 'Província'),
            SizedBox(height: height * 0.003),
            CustomSelectScrollbar(
              selectedText: controller.provinciTextControl,
              isExpanded: controller.isStrechedDropDown1,
              onTap: () {
                controller.isStrechedDropDown1 = !controller.isStrechedDropDown1;
                controller.isStrechedDropDown3 = false;
                controller.isStrechedDropDown2 = false;
              },
              maxHeight: height * 0.2,
              child: ListView.builder(
                itemCount: controller.provinceList.length,
                itemBuilder: (context, index) {
                  ProvinceModel province = controller.provinceList[index];
                  return GestureDetector(
                    onTap: () => controller.selectProvince(province),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(province.description.toString()),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        SizedBox(height: height * 0.01),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomInput().defaultFormInputLabal(
                controller.muniLoading ? 'Carregando município...' : 'Município'),
            SizedBox(height: height * 0.003),
            CustomSelectScrollbar(
              selectedText: controller.municipioTypeControllerText,
              isExpanded: controller.isStrechedDropDown3,
              onTap: () {
                if (controller.groupValueProvinceCode.isNotEmpty) {
                  controller.isStrechedDropDown3 = !controller.isStrechedDropDown3;
                  controller.isStrechedDropDown1 = false;
                  controller.isStrechedDropDown2 = false;
                } else {
                  showSnackBar(CustomSnackBar().errorSnackBar('Selecione primeiro a província'));
                }
              },
              maxHeight: height * 0.2,
              child: ListView.builder(
                itemCount: controller.municipioModel.length,
                itemBuilder: (context, index) {
                  MunicipioModel municipio = controller.municipioModel[index];
                  return GestureDetector(
                    onTap: () => controller.selectMunicipio(municipio),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(municipio.nomeMunicipio.toString()),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        SizedBox(height: height * 0.01),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomInput().defaultFormInputLabal(
                controller.bairroLoading ? 'Carregando bairro...' : 'Bairro'),
            SizedBox(height: height * 0.003),
            CustomSelectScrollbar(
              selectedText: controller.bairroTextControl,
              isExpanded: controller.isStrechedDropDown2,
              onTap: () {
                if (controller.groupValueMunCode.isNotEmpty) {
                  controller.isStrechedDropDown2 = !controller.isStrechedDropDown2;
                  controller.isStrechedDropDown1 = false;
                  controller.isStrechedDropDown3 = false;
                } else {
                  showSnackBar(CustomSnackBar().errorSnackBar('Selecione primeiro o município'));
                }
              },
              maxHeight: height * 0.2,
              child: ListView.builder(
                itemCount: controller.bairroModel.length,
                itemBuilder: (context, index) {
                  BairroModel bairro = controller.bairroModel[index];
                  return GestureDetector(
                    onTap: () => controller.selectBairro(bairro),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(bairro.nomeBairro.toString()),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        SizedBox(height: height * 0.02),

        CustomInput().defaultFormInputLabal('Endereço'),
        SizedBox(height: height * 0.003),
        CustomInput().formInputPrefixIcon(
            height,
            width,
            controller.addressController,
            Ionicons.location_outline,
            'text',
            'Digite o Endereço'),
        SizedBox(height: height * 0.03),

        SizedBox(
          width: width * 1,
          child: ElevatedButton.icon(
            icon: const SizedBox.shrink(),
            style: DefaultAppTheme().buttonFormStyle(),
            label: Padding(
              padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: controller.loading
                  ? LoadingIndicator.simpleLoading()
                  : Text(
                      "Cadastrar",
                      style: DefaultAppTheme().buttonTextStyle(),
                    ),
            ),
            onPressed: controller.loading ? null : () => onRegister(),
          ),
        ),
        SizedBox(height: height * 0.02),
      ],
    );
  }
}
