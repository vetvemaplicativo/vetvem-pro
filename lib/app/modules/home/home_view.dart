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
import '../../theme/app_theme.dart';
import '../../widgets/shimmer.dart';
import '../auth/register/register_controller.dart' show RegisterController;
import '../calc/calc_home_view.dart';
import 'home_controller.dart';
import 'profile_extras.dart';
import 'service_sheet.dart';
import 'travel_settings_view.dart';
import 'pending_actions.dart';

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
    return Scaffold(
      body: Obx(() {
        switch (controller.currentTab.value) {
          case 0: return const _InicioTab();
          case 1: return const _AgendaTab();
          case 2: return const _ServicosTab();
          case 3: return const _FinanceiroTab();
          case 4: return const _PerfilTab();
          default: return const _InicioTab();
        }
      }),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
            currentIndex: controller.currentTab.value,
            onTap: controller.changeTab,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textLight,
            selectedLabelStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                fontWeight: FontWeight.w600),
            unselectedLabelStyle:
                const TextStyle(fontFamily: 'Poppins', fontSize: 10),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Início'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.calendar_month_outlined),
                  activeIcon: Icon(Icons.calendar_month_rounded),
                  label: 'Agenda'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.medical_services_outlined),
                  activeIcon: Icon(Icons.medical_services_rounded),
                  label: 'Serviços'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  activeIcon: Icon(Icons.account_balance_wallet_rounded),
                  label: 'Financeiro'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Perfil'),
            ],
          )),
    );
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
