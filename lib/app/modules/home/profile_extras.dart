import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../widgets/vv_page.dart';
import 'home_controller.dart';

/// Segurança da conta: troca de senha por e-mail de redefinição.
class ProfileSecurityCard extends StatelessWidget {
  const ProfileSecurityCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HomeController>();
    final big = MediaQuery.textScalerOf(context).scale(14) > 16.5;
    final label = Row(
      children: [
        const Icon(Icons.lock_outline_rounded,
            size: 20, color: Vv2.textSecondary),
        const SizedBox(width: 10),
        Expanded(child: Text('Senha de acesso', style: Vv2.t(14, 20, 500))),
      ],
    );
    final button = TextButton(
      onPressed: c.requestPasswordReset,
      style: TextButton.styleFrom(minimumSize: const Size(0, Vv2.tapMin)),
      child:
          Text('Alterar senha', style: Vv2.t(14, 20, 700, color: Vv2.primary)),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: vvCard(),
      child: Material(
        type: MaterialType.transparency,
        child: big
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 8), child: label),
                  button,
                ],
              )
            : Row(children: [Expanded(child: label), button]),
      ),
    );
  }
}
