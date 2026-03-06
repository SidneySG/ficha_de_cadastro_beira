import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class CustomForStyle {
  matrizPredial(controller, height) {
    return Container(
      // color: Colors.amber,
      height: height * 0.45,
      child: SingleChildScrollView(
        controller: controller,
        child: Column(
          children: [
            Text(
              'ARTIGO - 7',
              style: DefaultAppTheme().formInputTextSizedStyle(25.0),
            ),
            Text(
              'Inscrição dos prédios urbanos',
              style: DefaultAppTheme().descriptionSizedTextStyle(13.0),
            ),
            SizedBox(
              height: height * 0.008,
            ),
            Text(
              '1. A inscrição ou actualização do prédio urbano no cadastro fiscal deve ser efectuado pelo respectivo proprietário, junto dos serviços competentes do Conselho da autarquia local.',
              style: DefaultAppTheme().descriptionSizedTextStyle(11.0),
            ),
            Text(
              '2. A inscrição e a actualização dos dados do cadastro fiscal devem ser efectuadas quando ocorram as seguintes situações:',
              style: DefaultAppTheme().descriptionSizedTextStyle(12.0),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'a) Obtenção da licença de utilização do prédio urbano;',
                style: DefaultAppTheme().descriptionSizedTextStyle(12.0),
              ),
            ),
            Text(
              'b) Conclusão das obras de construção ou de melhoramento que produzam alterações aos dados constantes do cadastro;',
              style: DefaultAppTheme().descriptionSizedTextStyle(12.0),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'c) Aquisição do prédio urbano.',
                style: DefaultAppTheme().descriptionSizedTextStyle(12.0),
              ),
            ),
            Text(
              '3. A inscrição ou actualização de dados no cadastro fiscal deve obedecer aos fluxos de alimentação e actualização do cadastro unificado da autarquia local, logo que os mesmos sejam implementados.',
              style: DefaultAppTheme().descriptionSizedTextStyle(12.0),
            ),
            SizedBox(
              height: height * 0.02,
            ),
            Text(
              'ARTIGO - 8',
              style: DefaultAppTheme().formInputTextSizedStyle(25.0),
            ),
            Text(
              'Registo oficioso dos prédios urbanos',
              style: DefaultAppTheme().descriptionSizedTextStyle(13.0),
            ),
            SizedBox(
              height: height * 0.008,
            ),
            Text(
              '1. O Conselho da autarquia local pode efectuar o registo oficioso dos prédios urbanos no cadastro fiscal, nos casos de falta de inscrição ou actualização dos dados do prédio urbano pelo proprietário.',
              style: DefaultAppTheme().descriptionSizedTextStyle(12.0),
            ),
            Text(
              '2. Devem ser, igualmente, registadas no cadastro fiscal as correcções e a reavaliação efectuadas, respectivamente, nos termos dos artigos 2 e 3 do presente Decreto.',
              style: DefaultAppTheme().descriptionSizedTextStyle(12.0),
            ),
          ],
        ),
      ),
    );
  }
}
