import 'package:chokwe_forms/Pages/Authentication/login.dart';
import 'package:chokwe_forms/Pages/Authentication/otp.dart';
import 'package:chokwe_forms/Pages/Errors/not_found.dart';
import 'package:chokwe_forms/Pages/Errors/outdated.dart';
import 'package:chokwe_forms/Pages/Errors/payments.dart';
import 'package:chokwe_forms/Pages/Splash/simple_splash.dart';
import 'package:chokwe_forms/Pages/dashboard/advanced_dashboard.dart';
import 'package:chokwe_forms/Pages/dashboard/dasboard.dart';
import 'package:chokwe_forms/Pages/dashboard/paymentsDashboard.dart';
import 'package:chokwe_forms/Pages/forms/Fines/fine_form.dart';
import 'package:chokwe_forms/Pages/forms/beira/matriz_predial/parcel_mapa_load.dart';
import 'package:chokwe_forms/Pages/forms/fixed_store/custom_fixed_store.dart';
import 'package:chokwe_forms/Pages/forms/matriz_predial/advanced_form.dart';
import 'package:chokwe_forms/Pages/forms/matriz_predial/beira/map_selection_page.dart';
import 'package:chokwe_forms/Pages/forms/others/others_form_validation.dart';
import 'package:chokwe_forms/Pages/forms/tae/maxixe_form.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/beira/map_screen.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/beira/vistoria_form_screen.dart';
import 'package:chokwe_forms/Pages/payments/ipa/confimation_page.dart';
import 'package:chokwe_forms/Pages/payments/printerPage.dart';
import 'package:chokwe_forms/Pages/fixedStore/fixed_store_list.dart';
import 'package:chokwe_forms/Pages/forms/fixed_store/banca_fixa.dart';
import 'package:chokwe_forms/Pages/forms/fixed_store/edit.dart';
import 'package:chokwe_forms/Pages/forms/fixed_store/ground.dart';
import 'package:chokwe_forms/Pages/forms/matriz_predial/form.dart';
import 'package:chokwe_forms/Pages/forms/matriz_predial/form_edit.dart';
import 'package:chokwe_forms/Pages/forms/matriz_predial/index.dart';
import 'package:chokwe_forms/Pages/forms/tae/tae_forms.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/solicitation.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/solicitationMaputo.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/terrenosForm.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/terrenosFormMaputo.dart';
import 'package:chokwe_forms/Pages/forms/transport/form.dart';
import 'package:chokwe_forms/Pages/immobile/immobile_list.dart';
import 'package:chokwe_forms/Pages/payments/check_out.dart';
import 'package:chokwe_forms/Pages/payments/fixedStore/payment_check.dart';
import 'package:chokwe_forms/Pages/payments/printer_selection.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

class DefaultRoutes {
  static Route<dynamic> generateRoutes(RouteSettings settings) {
    final routeArgs = settings.arguments;
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const DefaultSplashPage());
      case '/login':
        return MaterialPageRoute(builder: (_) => const AuthLoginPage());
      case '/dashboard':
        return MaterialPageRoute(builder: (_) => const AdvancedDashboardPage());
        // return MaterialPageRoute(builder: (_) => const DashboardPage());

      // case '/dashboard_inside':
      //   return PageTransition(
      //     duration: const Duration(milliseconds: 200),
      //     type: PageTransitionType.leftToRight,
      //     child: const DashboardPage(),
      //   );
      case '/dashboard_inside':
        return PageTransition(
          duration: const Duration(milliseconds: 200),
          type: PageTransitionType.leftToRight,
          child: const AdvancedDashboardPage(),
        );
      case '/otp':
        return MaterialPageRoute(builder: (_) => const OTPPage());
      case '/immobile_list_page':
        return MaterialPageRoute(builder: (_) => const ImmobileListPage());
      // case '/matriz_predial_form_2':
      //   return MaterialPageRoute(
      //       // builder: (_) => const AdvancedFormMatrizPredial());
      //       builder: (_) => const MapSelectionPage());
        
      case '/matriz_predial_form_2':
        return MaterialPageRoute(
            // builder: (_) => const AdvancedFormMatrizPredial());
            builder: (_) => MapDataMatrizPredialBeira());
      case '/bancas_fixas_form':
        return MaterialPageRoute(builder: (_) => const BancaFixaForm());

      case '/custom_bancas_fixas_form':
        return MaterialPageRoute(builder: (_) => const CustomBancaFixaForm());

      case '/fixed_store_list_page':
        return MaterialPageRoute(builder: (_) => const FixedStoreListPage());

      case '/tae_form':
        return MaterialPageRoute(builder: (_) => const TAEFormPage());

      case '/outdate_page':
        return MaterialPageRoute(builder: (_) => const OutdatedPage());

      case '/ipa_confirmation_page':
        return MaterialPageRoute(builder: (_) => const OtherFormsValidation());

      case '/fines_form':
        return MaterialPageRoute(builder: (_) => const FinesFormPage());

      case '/ground_form':
        return MaterialPageRoute(builder: (_) => const GroundFormPage());

      case '/tae_maxixe_form':
        return MaterialPageRoute(builder: (_) => const MaxixeTaeFormPage());

      case '/terreno_form':
        if (routeArgs != null) {
          return MaterialPageRoute(
              builder: (_) => TerrenosForm(
                    solicitationId: routeArgs.toString(),
                  ));
        }
        return _errorRoute();
      case '/land_inspection_form_beira':
        if (routeArgs != null) {
          return MaterialPageRoute(
              builder: (_) => TerrenosFormMaputp(
                    solicitationId: routeArgs.toString(),
                  ));
        }
        return _errorRoute();
      
      case '/land_inspection_map_beira':
        return MaterialPageRoute(builder: (_) => const MapScreen());

      case '/car_registration':
        return MaterialPageRoute(builder: (_) => const TransportForm());

      case '/land_solicitations':
        return MaterialPageRoute(
            builder: (_) => const SolicitationTerrenoPage());

      case '/land_solicitations_maputo':
        return MaterialPageRoute(
            builder: (_) => const SolicitationTerrenoMaputoPage());

      case '/other_tax_form_validation':
        return MaterialPageRoute(
            builder: (_) => const OthersFormValidationPage());

      case '/payments_dashboard':
        return PageTransition(
          duration: const Duration(milliseconds: 200),
          type: PageTransitionType.rightToLeft,
          child: const PaymentDashboardPage(),
        );

      case '/printer_page':
        if (routeArgs != null) {
          return PageTransition(
            duration: const Duration(milliseconds: 200),
            type: PageTransitionType.rightToLeft,
            child: ReceiptScreen(
              paymentDetails: routeArgs,
            ),
          );
        }
        return _errorRoute();
      case '/payment_validat':
        return PageTransition(
          duration: const Duration(milliseconds: 200),
          type: PageTransitionType.rightToLeft,
          child: const PaymentCheckFixedStorePage(),
        );

      case '/check_out_page':
        if (routeArgs != null) {
          return PageTransition(
            duration: const Duration(milliseconds: 200),
            type: PageTransitionType.rightToLeft,
            child: CheckOutPage(
              paymentInfo: routeArgs,
            ),
          );
        }
        return _errorRoute();

      case '/payment_confirmation_page':
        if (routeArgs != null) {
          return PageTransition(
            duration: const Duration(milliseconds: 200),
            type: PageTransitionType.rightToLeft,
            child: PaymentConfirmPage(
              paymentDetails: routeArgs,
            ),
          );
        }
        return _errorRoute();
      
      case '/terreno_form_maputo':
        if (routeArgs != null) {
          return MaterialPageRoute(
              builder: (_) =>  VistoriaFormScreen(terrenoId: routeArgs.toString()));
        }
        return _errorRoute();

      case '/printer_selection':
          return PageTransition(
            duration: const Duration(milliseconds: 200),
            type: PageTransitionType.rightToLeft,
            child: const PrinterSelectionPage(),
          );

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(builder: (_) => const NotFoundErrorPage());
  }
}
