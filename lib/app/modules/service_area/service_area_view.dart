import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/vv2/vv2_tokens.dart';
import '../../widgets/vv_buttons.dart';
import '../../widgets/vv_page.dart';
import 'service_area_controller.dart';
import 'widgets/service_area_selector.dart';

class ServiceAreaView extends GetView<ServiceAreaController> {
  const ServiceAreaView({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: vvScreenTheme(context),
      child: Scaffold(
        backgroundColor: Vv2.canvas,
        body: Column(
          children: [
            const VvPageHeader('Área de atuação', back: true),
            Expanded(
              child: Obx(() {
                if (controller.isLoadingExisting.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Vv2.primary),
                  );
                }
                return DefaultTextStyle.merge(
                  style: const TextStyle(fontFamily: Vv2.fontFamily),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                        Vv2.gutter, Vv2.gutter, Vv2.gutter, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Onde você atende?', style: Vv2.t(20, 28, 700)),
                        const SizedBox(height: 4),
                        Text(
                          'Tutores só encontram você nos bairros e cidades '
                          'que você escolher aqui.',
                          style:
                              Vv2.t(14, 20, 400, color: Vv2.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        const ServiceAreaSelector(),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Vv2.gutter, 8, Vv2.gutter, 12),
            child: Obx(() => VvPillButton(
                  label: 'Salvar área de atuação',
                  loading: controller.isSaving.value,
                  onTap: controller.isSaving.value ? null : controller.save,
                )),
          ),
        ),
      ),
    );
  }
}
