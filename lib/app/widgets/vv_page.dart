import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/vv2/vv2_tokens.dart';
import '../theme/vv2/vv_icons.dart';

/// Cabeçalho azul das telas do redesign 2.0. Com [back] mostra o botão voltar
/// (telas abertas por cima); sem ele é o cabeçalho das abas.
class VvPageHeader extends StatelessWidget {
  final String title;
  final bool back;
  const VvPageHeader(this.title, {super.key, this.back = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Vv2.brand,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              Vv2.gutter, back ? 12 : 16, Vv2.gutter, back ? 20 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (back) ...[
                Semantics(
                  button: true,
                  label: 'Voltar',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Get.back(),
                    child: Container(
                      width: Vv2.tapMin,
                      height: Vv2.tapMin,
                      decoration: const BoxDecoration(
                          color: Vv2.surface, shape: BoxShape.circle),
                      child: const Center(
                          child: VvIcon(VvFn.back,
                              size: 20, color: Vv2.primary)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Semantics(
                header: true,
                child: Text(title, style: Vv2.t(24, 32, 700, color: Vv2.onBrand)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tema local das telas e folhas migradas: fonte, campos, botões e chaves.
/// O tema global do app não muda.
ThemeData vvScreenTheme(BuildContext context) {
  final base = Theme.of(context);
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Vv2.rControl),
      borderSide: BorderSide(color: c, width: w));
  return base.copyWith(
    // cor do brilho ao chegar no fim da rolagem
    colorScheme: base.colorScheme.copyWith(secondary: Vv2.brand),
    textTheme: base.textTheme.apply(fontFamily: Vv2.fontFamily),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Vv2.surface,
      hintStyle: Vv2.t(14, 20, 400, color: Vv2.outline),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: border(Vv2.divider),
      enabledBorder: border(Vv2.divider),
      focusedBorder: border(Vv2.primary, 2),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Vv2.primary,
        backgroundColor: Vv2.surface,
        minimumSize: const Size(0, Vv2.tapMin),
        side: const BorderSide(color: Vv2.primary),
        shape: const StadiumBorder(),
        textStyle: Vv2.t(14, 20, 600),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      ),
    ),
  );
}

/// Cartão branco padrão.
BoxDecoration vvCard({Color color = Vv2.surface}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(Vv2.rCard),
      boxShadow: Vv2.cardShadow,
    );
