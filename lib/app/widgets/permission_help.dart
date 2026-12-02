import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'vv_buttons.dart';
import 'vv_sheet.dart';

/// Mostrado quando o acesso à câmera/fotos foi negado ao enviar documento.
/// Sem isso, o seletor falhava em silêncio e a pessoa achava que o envio
/// estava quebrado. No iOS abre os Ajustes do app; no Android explica o caminho.
class PermissionHelp {
  static void show(ImageSource source) {
    final isCamera = source == ImageSource.camera;
    final what = isCamera ? 'à câmera' : 'às fotos';
    final context = Get.context;
    if (context == null) return;
    showVvSheet<void>(
      context,
      (ctx) => VvSheet(
        title: 'Precisamos de permissão',
        subtitle: Platform.isIOS
            ? 'O VetVem Pro não tem acesso $what do seu iPhone. '
                'Toque em "Abrir Ajustes", permita o acesso e volte ao app. '
                'Se preferir, escolha a outra opção (${isCamera ? 'Galeria' : 'Câmera'}).'
            : 'O VetVem Pro não tem acesso $what do seu celular. '
                'Vá em Configurações → Apps → VetVem Pro → Permissões e libere '
                '${isCamera ? 'a Câmera' : 'Fotos e mídia'}. '
                'Se preferir, escolha a outra opção (${isCamera ? 'Galeria' : 'Câmera'}).',
        actions: [
          if (Platform.isIOS)
            VvPillButton(
              label: 'Abrir Ajustes',
              onTap: () async {
                Navigator.of(ctx).pop();
                await launchUrl(Uri.parse('app-settings:'));
              },
            ),
          VvPillButton(
            label: 'Agora não',
            kind: VvPillKind.outlined,
            onTap: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }
}
