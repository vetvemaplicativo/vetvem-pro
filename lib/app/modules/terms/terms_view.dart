import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../theme/vv2/vv2_tokens.dart';
import '../../widgets/vv_buttons.dart';
import '../../widgets/vv_page.dart';
import 'terms_content.dart';

/// Tela de Termos de Uso.
/// - readOnly: consulta pelo perfil (sem checkbox/botões)
/// - onAccept: chamado após o aceite (o registro no Firestore é feito por
///   [TermsView.recordAcceptance], chame-a no fluxo apropriado)
class TermsView extends StatefulWidget {
  final bool readOnly;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  const TermsView({
    super.key,
    this.readOnly = false,
    this.onAccept,
    this.onDecline,
  });

  /// Grava o aceite no doc do usuário logado (merge — serve para doc novo ou
  /// conta antiga passando pelo gate do login).
  static Future<void> recordAcceptance() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'termos_aceitos': true,
      'termos_aceitos_em': FieldValue.serverTimestamp(),
      'termos_versao': termsVersion,
    }, SetOptions(merge: true));
  }

  /// Gate do login: se a conta ainda não aceitou os termos, mostra a tela.
  /// Retorna true se o acesso pode prosseguir.
  static Future<bool>? _inFlight;

  // Chamadas simultâneas (splash + login, por exemplo) compartilham a mesma
  // tela em vez de empilhar uma por cima da outra.
  static Future<bool> ensureAccepted() {
    return _inFlight ??= _ensureAccepted().whenComplete(() => _inFlight = null);
  }

  static Future<bool> _ensureAccepted() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final d = doc.data();
      // Só libera se aceitou a versão VIGENTE: ao publicar novos termos
      // (termsVersion), contas antigas voltam a ver a tela uma única vez.
      if (d?['termos_aceitos'] == true && d?['termos_versao'] == termsVersion) {
        return true;
      }
    } catch (_) {
      return true; // sem rede: não bloqueia; o gate roda de novo no próximo login
    }
    final accepted = await Get.to<bool>(
          () => TermsView(
            onAccept: () => Get.back(result: true),
            onDecline: () => Get.back(result: false),
          ),
          fullscreenDialog: true,
        ) ??
        false;
    if (accepted) await recordAcceptance();
    return accepted;
  }

  @override
  State<TermsView> createState() => _TermsViewState();
}

class _TermsViewState extends State<TermsView> {
  final _scroll = ScrollController();
  bool _checked = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Vv2.surface,
      body: Column(
        children: [
          VvPageHeader('Termos de Uso', back: widget.readOnly),
          Expanded(
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.all(Vv2.gutter),
                child: Text(termsText, style: Vv2.t(15, 24, 400)),
              ),
            ),
          ),
          if (!widget.readOnly)
            Container(
              padding:
                  const EdgeInsets.fromLTRB(Vv2.gutter, 8, Vv2.gutter, 12),
              decoration: const BoxDecoration(
                  color: Vv2.surface, boxShadow: Vv2.overlayShadow),
              child: SafeArea(
                top: false,
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        value: _checked,
                        activeColor: Vv2.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (v) =>
                            setState(() => _checked = v ?? false),
                        title: Text(
                          'Li e aceito os Termos de Uso e a Política de Privacidade',
                          style: Vv2.t(14, 20, 500),
                        ),
                      ),
                      const SizedBox(height: 4),
                      VvPillButton(
                        label: 'Concordar e continuar',
                        onTap: _checked ? widget.onAccept : null,
                      ),
                      TextButton(
                        onPressed: widget.onDecline ?? () => Get.back(),
                        style: TextButton.styleFrom(
                            minimumSize: const Size(0, Vv2.tapMin)),
                        child: Text('Recusar',
                            style:
                                Vv2.t(15, 20, 600, color: Vv2.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
