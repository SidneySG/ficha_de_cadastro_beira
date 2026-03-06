import 'dart:async';
import 'dart:convert';

import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/auth.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/requests/nic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NicValidationController extends ChangeNotifier {
  final _formKey = GlobalKey<FormState>();
  final memberNicController = TextEditingController();
  final firstNameNicController = TextEditingController();
  final companyNameNicController = TextEditingController();
  final lastNameNicController = TextEditingController();
  final phoneNumberNicController = TextEditingController();
  final bairroController = TextEditingController();
  final phoneNumberOptionalController = TextEditingController();
  final fixedCellPhoneController = TextEditingController();
  final addressController = TextEditingController();

 
  final List<bool> _selectedAccountType = <bool>[true, false];
  List<bool> get selectedAccountType => _selectedAccountType;

  bool _nicRegistrationControl = false;
  bool get nicRegistrationControl => _nicRegistrationControl;
  set nicRegistrationControl(bool value) {
    _nicRegistrationControl = value;
    notifyListeners();
  }

  bool _isLegalAccount = false;
  bool get isLegalAccount => _isLegalAccount;
  set isLegalAccount(bool value) {
    _isLegalAccount = value;
    notifyListeners();
  }

  bool _nicSuccess = false;
  bool get nicSuccess => _nicSuccess;
  set nicSuccess(bool value) {
    _nicSuccess = value;
    notifyListeners();
  }

  bool _nicValid = false;
  bool get nicValid => _nicValid;
  set nicValid(bool value) {
    _nicValid = value;
    notifyListeners();
  }

  bool _loading = false;
  bool get loading => _loading;
  set loading(bool value) {
    _loading = value;
    notifyListeners();
  }

  bool _showNicDetails = false;
  bool get showNicDetails => _showNicDetails;
  set showNicDetails(bool value) {
    _showNicDetails = value;
    notifyListeners();
  }

  bool _showNicValidatedDetails = false;
  bool get showNicValidatedDetails => _showNicValidatedDetails;
  set showNicValidatedDetails(bool value) {
    _showNicValidatedDetails = value;
    notifyListeners();
  }

  bool _reduceAnimatedSize = false;
  bool get reduceAnimatedSize => _reduceAnimatedSize;
  set reduceAnimatedSize(bool value) {
    _reduceAnimatedSize = value;
    notifyListeners();
  }

  bool _animatedResgistrationSize = false;
  bool get animatedResgistrationSize => _animatedResgistrationSize;
  set animatedResgistrationSize(bool value) {
    _animatedResgistrationSize = value;
    notifyListeners();
  }

  bool _validateOtp = false;
  bool get validateOtp => _validateOtp;
  set validateOtp(bool value) {
    _validateOtp = value;
    notifyListeners();
  }

  bool _isStrechedDropDown1 = false;
  bool get isStrechedDropDown1 => _isStrechedDropDown1;
  set isStrechedDropDown1(bool value) {
    _isStrechedDropDown1 = value;
    notifyListeners();
  }

  bool _isStrechedDropDown3 = false;
  bool get isStrechedDropDown3 => _isStrechedDropDown3;
  set isStrechedDropDown3(bool value) {
    _isStrechedDropDown3 = value;
    notifyListeners();
  }

  bool _isStrechedDropDown = false;
  bool get isStrechedDropDown => _isStrechedDropDown;
  set isStrechedDropDown(bool value) {
    _isStrechedDropDown = value;
    notifyListeners();
  }

  bool _isStrechedDropDown2 = false;
  bool get isStrechedDropDown2 => _isStrechedDropDown2;
  set isStrechedDropDown2(bool value) {
    _isStrechedDropDown2 = value;
    notifyListeners();
  }

  bool _muniLoading = false;
  bool get muniLoading => _muniLoading;
  set muniLoading(bool value) {
    _muniLoading = value;
    notifyListeners();
  }

  bool _bairroLoading = false;
  bool get bairroLoading => _bairroLoading;
  set bairroLoading(bool value) {
    _bairroLoading = value;
    notifyListeners();
  }

  bool _provinceLoading = false;
  bool get provinceLoading => _provinceLoading;
  set provinceLoading(bool value) {
    _provinceLoading = value;
    notifyListeners();
  }

  String _errorDescription = '';
  String get errorDescription => _errorDescription;
  set errorDescription(String value) {
    _errorDescription = value;
    notifyListeners();
  }
  
  void clearError() {
    if (_errorDescription.isNotEmpty) {
      _errorDescription = '';
      notifyListeners();
    }
  }

  String _nicDescription = '';
  String get nicDescription => _nicDescription;
  set nicDescription(String value) {
    _nicDescription = value;
    notifyListeners();
  }

  String _otpCodeText = '';
  String get otpCodeText => _otpCodeText;
  set otpCodeText(String value) {
    _otpCodeText = value;
    notifyListeners();
  }

  String _municipioTypeControllerText = 'Selecione o município';
  String get municipioTypeControllerText => _municipioTypeControllerText;
  set municipioTypeControllerText(String value) {
    _municipioTypeControllerText = value;
    notifyListeners();
  }

  String _stringAccountTypeText = '';
  String get stringAccountTypeText => _stringAccountTypeText;
  set stringAccountTypeText(String value) {
    _stringAccountTypeText = value;
    notifyListeners();
  }

  String _bairroTextControl = 'Selecione o bairro';
  String get bairroTextControl => _bairroTextControl;
  set bairroTextControl(String value) {
    _bairroTextControl = value;
    notifyListeners();
  }

  String _provinciTextControl = 'Selecione a província';
  String get provinciTextControl => _provinciTextControl;
  set provinciTextControl(String value) {
    _provinciTextControl = value;
    notifyListeners();
  }

  String _groupValueProvinceCode = '';
  String get groupValueProvinceCode => _groupValueProvinceCode;
  set groupValueProvinceCode(String value) {
    _groupValueProvinceCode = value;
    notifyListeners();
  }

  String _groupValueMunCode = '';
  String get groupValueMunCode => _groupValueMunCode;
  set groupValueMunCode(String value) {
    _groupValueMunCode = value;
    notifyListeners();
  }

  int _foundimovelText = 0;
  int get foundimovelText => _foundimovelText;
  set foundimovelText(int value) {
    _foundimovelText = value;
    notifyListeners();
  }

  int _foundFixedStoreCount = 0;
  int get foundFixedStoreCount => _foundFixedStoreCount;
  set foundFixedStoreCount(int value) {
    _foundFixedStoreCount = value;
    notifyListeners();
  }

  int? _groupValue1;
  int? get groupValue1 => _groupValue1;
  set groupValue1(int? value) {
    _groupValue1 = value;
    notifyListeners();
  }

  int? _groupValue;
  int? get groupValue => _groupValue;
  set groupValue(int? value) {
    _groupValue = value;
    notifyListeners();
  }

  int? _groupValue3;
  int? get groupValue3 => _groupValue3;
  set groupValue3(int? value) {
    _groupValue3 = value;
    notifyListeners();
  }

  List<BairroModel> bairroModel = [];
  List<MunicipioModel> municipioModel = [];
  List<ProvinceModel> provinceList = [];
  List<String> bairroList = [];

  void toggleAccountType(int index) {
    for (int i = 0; i < _selectedAccountType.length; i++) {
      _selectedAccountType[i] = i == index;
    }
    _isLegalAccount = _selectedAccountType[1];
    _stringAccountTypeText = _isLegalAccount ? 'Jurídico' : 'Normal';
    notifyListeners();
  }
  
  void toggleRegistrationControl() {
    animatedResgistrationSize = !animatedResgistrationSize;
    if (_nicRegistrationControl) {
      _nicRegistrationControl = false;
    } else {
      Future.delayed(const Duration(milliseconds: 700), () {
        _nicRegistrationControl = true;
        notifyListeners();
      });
    }
    notifyListeners();
  }
  
  Future<void> sendNicCode(BuildContext context, bool isFixedStoreValidate, Function showSnackBar) async {
    if (phoneNumberNicController.text.isEmpty) {
      errorDescription = 'Digite o número de celular';
      startTimer();
      notifyListeners();
    } else {
      if (!nicSuccess) {
        loading = true;
        notifyListeners();
        
       
        SharedPreferences prefs = await SharedPreferences.getInstance();
        var agenteMunicipio = prefs.getString(PreferencesKeys.userMunicipio);
        
        var resp = await NicRequests().verify(
            memberNicController.text,
            phoneNumberNicController.text,
            agenteMunicipio,
            isFixedStoreValidate);
        var jsonresp = jsonDecode(resp);

        if (jsonresp['is_valid']) {
          var send_otp = jsonresp['sended'];

          await SystemServices().saveNicInPreferences(
              jsonresp['nic'].toString(),
              jsonresp['full_name'],
              phoneNumberNicController.text);
              
        
          bool isImmobileValidate = !isFixedStoreValidate;
          
          if (isImmobileValidate) {
            if (jsonresp['total_immobile'] >= 1) {
              prefs.setString(PreferencesKeys.userImoveis,
                  jsonEncode(jsonresp['immobile']));
            }
            if (send_otp) {
              nicDescription = jsonresp['full_name'];
              foundimovelText = jsonresp['total_immobile'];
              errorDescription = jsonresp['message'];
            } else {
              nicDescription = jsonresp['full_name'];
              foundimovelText = jsonresp['total_immobile'];
              loading = false;
              showNicValidatedDetails = true;
              reduceAnimatedSize = true;
              nicSuccess = true;
              validateOtp = false;
              // errorDescription = jsonresp['message'];
            }
          } else if (isFixedStoreValidate) {
            if (jsonresp['total_fixed_store'] >= 1) {
              prefs.setString(PreferencesKeys.userFixedStore,
                  jsonEncode(jsonresp['fixed_store']));
            }

            if (send_otp) {
              validateOtp = jsonresp['sended'];
              nicDescription = jsonresp['full_name'];
              foundFixedStoreCount = jsonresp['total_fixed_store'];
              errorDescription = jsonresp['message'];
              loading = false;
            } else {
              nicDescription = jsonresp['full_name'];
              foundFixedStoreCount = jsonresp['total_fixed_store'];
              // errorDescription = jsonresp['message'];
              loading = false;
              showNicValidatedDetails = true;
              reduceAnimatedSize = true;
              nicSuccess = true;
              validateOtp = false;
            }
            
          } else {
            validateOtp = jsonresp['sended'];
            nicDescription = jsonresp['full_name'];
            showNicValidatedDetails = true;
            reduceAnimatedSize = true;
            nicSuccess = true;
            // errorDescription = jsonresp['message'];
          }

          startTimer();
        } else {
          errorDescription = jsonresp['message'];
          startTimer();
          showSnackBar(CustomSnackBar().errorSnackBar(jsonresp['message']));
        }
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> sendTheOTPCdoe(Function redirectToForm) async {
    loading = true;
    errorDescription = '';
    notifyListeners();
    
    var data = <String, dynamic>{};
    data['contact'] = '258${phoneNumberNicController.text}';
    data['otp_code'] = otpCodeText;
    var resp = await AuthRequest().sendOtpVerification(data);
    var jsonresp = jsonDecode(resp);
    
    if (jsonresp['valid']) {
      loading = false;
      showNicValidatedDetails = true;
      reduceAnimatedSize = true;
      nicSuccess = true;
      validateOtp = false;
      redirectToForm();
    } else {
      loading = false;
      errorDescription = jsonresp['message'];
      startTimer();
    }
    notifyListeners();
  }
  
  Future<void> registerNic(Function showSnackBar) async {
    if (!nicSuccess) {
      loading = true;
      notifyListeners();
      
      if (verifyRegistrationFields()) {
        var resp = await NicRequests().register(
            firstNameNicController.text,
            lastNameNicController.text,
            '258${phoneNumberNicController.text}',
            groupValueMunCode,
            bairroController.text,
            companyNameNicController.text,
            stringAccountTypeText,
            addressController.text,
            '258${phoneNumberOptionalController.text}',
            fixedCellPhoneController.text
            
            );
        var jsonresp = jsonDecode(resp);

        if (jsonresp['created']) {
          await SystemServices().saveNicInPreferences(jsonresp['nic'],
              jsonresp['message'], phoneNumberNicController.text);
          
          nicDescription = jsonresp['nic'];
          errorDescription = jsonresp['message'];
          reduceAnimatedSize = true;
          animatedResgistrationSize = false;
          showNicDetails = true;
          nicSuccess = true;
          
          startTimer();
        } else {
          errorDescription = jsonresp['message'];
          startTimer();
        }
      }

      loading = false;
      notifyListeners();
    }
  }

  bool verifyRegistrationFields() {
    if (isLegalAccount) {
      if (firstNameNicController.text.isEmpty ||
          lastNameNicController.text.isEmpty ||
          companyNameNicController.text.isEmpty ||
          phoneNumberNicController.text.isEmpty ||
          groupValueMunCode.isEmpty ||
          bairroTextControl == 'Selecione o bairro') {
        errorDescription = 'Por favor, preencha todos os campos';
        startTimer();
        notifyListeners();
        return false;
      } else {
        return true;
      }
    } else {
      if (firstNameNicController.text.isEmpty ||
          lastNameNicController.text.isEmpty ||
          phoneNumberNicController.text.isEmpty ||
          groupValueMunCode.isEmpty ||
          bairroTextControl == 'Selecione o bairro') {
        errorDescription = 'Por favor, preencha todos os campos';
        startTimer();
        notifyListeners();
        return false;
      } else {
        return true;
      }
    }
  }

  Timer? _timer;
  
  void startTimer() {
    if (_timer != null) _timer!.cancel();
    int _start = 4;
    const oneSec = const Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          timer.cancel();
          errorDescription = '';
          notifyListeners();
        } else {
          _start--;
        }
      },
    );
  }

  void redirectToForm(BuildContext context, String routeName, bool directRedirection, int foundimovelText, int foundFixedStoreCount) {
    Navigator.of(context).pop();
    if (directRedirection) {
      Navigator.of(context).pushNamed(routeName);
    } else {
      if (foundimovelText > 0) {
        Navigator.of(context).pushNamed('/immobile_list_page');
      } else if (foundFixedStoreCount > 0) {
        Navigator.of(context).pushNamed('/fixed_store_list_page');
      } else {
        Navigator.of(context).pushNamed(routeName);
      }
    }
  }

  
  Future<void> getProvinceAssets() async {
    provinceLoading = true;
    var resp = await GenericRequest().getProvinceAssets();
    var respData = jsonDecode(resp);

    provinceList.clear();
    respData.forEach((item) => provinceList.add(ProvinceModel.fromJson(item)));
    
    provinceLoading = false;
  }

  Future<void> getMunicipioAssets(String provinceCode) async {
    muniLoading = true;
    
    var data = <String, dynamic>{};
    data['province'] = provinceCode;
    var resp = await GenericRequest().getMunicipio(data); 
    var jsonData = jsonDecode(resp);
    
    municipioModel.clear();
    if (jsonData.containsKey('data')) {
      jsonData['data'].forEach((item) => municipioModel.add(MunicipioModel.fromJson(item)));
    }
    
    muniLoading = false;
    notifyListeners();
  }
  
  Future<void> getBairroAssets(String municipioCode) async {
    bairroLoading = true;
    
    var data = <String, dynamic>{};
    data['municipio'] = municipioCode;
    var resp = await GenericRequest().getBairro(data);
    var jsonData = jsonDecode(resp);

    bairroModel.clear();
    bairroList.clear();
    if (jsonData.containsKey('data')) {
      jsonData['data'].forEach((item) {
        bairroModel.add(BairroModel.fromJson(item));
        bairroList.add(BairroModel.fromJson(item).nomeBairro.toString());
      });
    }
    
    bairroLoading = false;
    notifyListeners();
  }
  
  void selectProvince(ProvinceModel province) {
    provinciTextControl = province.description.toString();
    groupValueProvinceCode = province.code.toString();
    municipioTypeControllerText = 'Selecione o município';
    groupValueMunCode = '';
    bairroTextControl = 'Selecione o bairro';
    municipioModel.clear();
    bairroModel.clear();
    bairroList.clear();
    getMunicipioAssets(province.code.toString());
    isStrechedDropDown1 = false;
    notifyListeners();
  }

  void selectMunicipio(MunicipioModel municipio) {
    municipioTypeControllerText = municipio.nomeMunicipio.toString();
    groupValueMunCode = municipio.idMunicipio.toString();
    bairroTextControl = 'Selecione o bairro';
    bairroModel.clear();
    bairroList.clear();
    getBairroAssets(municipio.idMunicipio.toString());
    isStrechedDropDown3 = false;
    notifyListeners();
  }
  
  void selectBairro(BairroModel bairro) {
    bairroTextControl = bairro.nomeBairro.toString();
    isStrechedDropDown2 = false;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_timer != null) _timer!.cancel();
    memberNicController.dispose();
    firstNameNicController.dispose();
    companyNameNicController.dispose();
    lastNameNicController.dispose();
    phoneNumberNicController.dispose();
    bairroController.dispose();
    super.dispose();
  }
}