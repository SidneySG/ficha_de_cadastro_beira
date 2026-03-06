class BaseConst {
  static int hexColorCode(String color) {
    int hex = 0xff;
    String colors = '${0xff}$color';
    int? test = int.parse(colors, radix: 16);
    return test;
  }
}

class StringsConst {
  static const String matrizPredialTitle = 'Matriz Predial';
  static const String groundTitle = 'Terreno';
  static const String immobile = 'Imóveis';
  static const String matrizBancaFixa = 'Banca Fixa';
  static const String taeFormDescription = 'TAE';
  static const String veiculosDescription = 'Transportes Públicos';
  static const String fixedStoreList = 'Estabeleccimentos';
  static const String terrenoSolicitation = 'Pedidos';
  static const String checkOutPage = 'Pagamento';
  static const String noTitle = '';
  static const String page_404 = 'Not Found';
  static const String otherFormList = 'Outras taxas';
  static const String immobileListDesc =
      'Lista de todos os imóveis do munícipe, podendo editar ou fazer um novo registro.';
  static const String taxPaymentDescription =
      'Para realizar o pagamento, o agente deverá inserir o número de celular do munícipe, que passará por um processo de verificação. Após a verificação, será exibida uma lista com as taxas pendentes. O agente poderá selecionar uma dessas taxas e proceder com o pagamento de forma simples e rápida, garantindo que as dívidas sejam quitadas de maneira eficiente.';
  static const String otherTaxLisDec =
      'Selecione o tipo de imposto e será carregada uma lista das taxas aplicáveis com base na escolha.';
}
