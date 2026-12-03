import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/reauth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../terms/terms_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../services/taxonomy_service.dart';
import '../../widgets/shimmer.dart';
import '../../widgets/vv_chip.dart';
import '../../widgets/vv_buttons.dart';
import '../../widgets/vv_page.dart';
import '../../widgets/vv_sheet.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../theme/vv2/vv_icons.dart';
import '../auth/register/register_controller.dart' show RegisterController;
import '../calc/calc_home_view.dart';
import 'home_controller.dart';
import 'home_nav_v2.dart';
import 'profile_extras.dart';
import 'service_sheet.dart';
import 'travel_settings_view.dart';
import 'pending_actions.dart';
import '../../widgets/pet_avatar.dart';

part 'home_tab_inicio.dart';
part 'home_notifications.dart';
part 'home_tab_agenda.dart';
part 'home_tab_servicos.dart';
part 'home_tab_financeiro.dart';
part 'home_tab_perfil.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    // "Voltar" em outra aba leva ao Início; no Início, sai do app.
    return Obx(() => PopScope(
          canPop: controller.currentTab.value == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.changeTab(0);
          },
          child: Scaffold(
            body: Obx(() {
              switch (controller.currentTab.value) {
                case 0:
                  return const _InicioTab();
                case 1:
                  return const _AgendaTab();
                case 2:
                  return const _ServicosTab();
                case 3:
                  return const _FinanceiroTab();
                case 4:
                  return const _PerfilTab();
                default:
                  return const _InicioTab();
              }
            }),
            bottomNavigationBar: Obx(() => HomeNavV2(
                  currentIndex: controller.currentTab.value,
                  onTap: controller.changeTab,
                )),
          ),
        ));
  }
}

// ─── Aba Início ───────────────────────────────────────────────────────────────

/// Nomes de todos os animais de um pedido com vários animais (para a busca).
String _allPetNames(Map<String, String> appt) {
  try {
    return (jsonDecode(appt['petsJson'] ?? '[]') as List)
        .map((p) => (p is Map ? (p['name'] ?? '') : '').toString())
        .join(' ');
  } catch (_) {
    return '';
  }
}
