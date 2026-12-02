import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../services/analytics_service.dart';
import '../../../services/password_reset_service.dart';
import '../../../theme/vv2/vv2_tokens.dart';
import '../../../widgets/vv_buttons.dart';
import '../../../widgets/vv_page.dart';
import '../../../widgets/vv_sheet.dart';
import '../../../widgets/vv_snack.dart';
import '../../terms/terms_view.dart';
import '../../../services/profile_gate.dart';

class LoginController extends GetxController {
  final _firebase = FirebaseAuth.instance;
  final _analytics = Get.find<AnalyticsService>();

  final emailCtrl    = TextEditingController();
  final passwordCtrl = TextEditingController();
  final isLoading    = false.obs;
  final obscure      = true.obs;

  Future<void> login() async {
    final email = emailCtrl.text.trim();
    final pass  = passwordCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      _snackWarn('Preencha e-mail e senha');
      return;
    }
    isLoading.value = true;
    try {
      final credential = await _firebase.signInWithEmailAndPassword(
          email: email, password: pass);
      // Verifica se é profissional — bloqueia tutores tentando logar aqui
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .get();
      if (doc.exists && doc.data()?['role'] != 'professional') {
        await _firebase.signOut();
        _snackError('Esta conta é de um tutor. Use o app VetVem.');
        return;
      }
      if (doc.data()?['blocked'] == true) {
        await _firebase.signOut();
        _snackError('Conta bloqueada. Entre em contato com o suporte.');
        return;
      }
      if (!await TermsView.ensureAccepted()) {
        await _firebase.signOut();
        _snackError('É necessário aceitar os Termos de Uso para usar o app.');
        return;
      }
      _analytics.logLogin('email');
      await ProfileGate.goNext();
    } on FirebaseAuthException catch (e) {
      _snackError(_mapError(e));
    } catch (_) {
      _snackError('Sem conexão. Verifique sua internet.');
    } finally {
      isLoading.value = false;
    }
  }

  void forgotPassword() {
    final context = Get.context;
    if (context == null) return;
    final ctrl = TextEditingController(text: emailCtrl.text.trim());
    showVvSheet<void>(
      context,
      (ctx) => Theme(
        data: vvScreenTheme(ctx),
        child: VvSheet(
          title: 'Recuperar senha',
          subtitle:
              'Informe seu e-mail e enviaremos um link para redefinir sua senha.',
          actions: [
            Obx(() => VvPillButton(
                  label: 'Enviar',
                  loading: isLoading.value,
                  onTap: isLoading.value
                      ? null
                      : () => _sendResetEmail(ctrl.text.trim()),
                )),
            VvPillButton(
              label: 'Cancelar',
              kind: VvPillKind.outlined,
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
          children: [
            Material(
              type: MaterialType.transparency,
              child: TextField(
                controller: ctrl,
                keyboardType: TextInputType.emailAddress,
                style: Vv2.t(16, 24, 500),
                decoration: const InputDecoration(hintText: 'seu@email.com'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendResetEmail(String email) async {
    if (email.isEmpty) {
      _snackError('Informe seu e-mail.');
      return;
    }
    isLoading.value = true;
    try {
      if (!await PasswordResetService.send(email)) {
        _snackError('Erro ao enviar e-mail. Tente novamente.');
        return;
      }
      Get.back();
      vvSnack('Pronto!',
          'Se houver uma conta com este e-mail, enviamos o link. Verifique sua caixa de entrada.',
          kind: VvSnackKind.success, duration: const Duration(seconds: 4));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        _snackError('Nenhuma conta encontrada com este e-mail.');
      } else {
        _snackError('Erro ao enviar e-mail. Tente novamente.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithGoogle() async {
    isLoading.value = true;
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebase.signInWithCredential(credential);
      final user = userCredential.user!;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      // Bloqueia tutores tentando logar aqui
      if (doc.exists && doc.data()?['role'] == 'tutor') {
        await _firebase.signOut();
        await GoogleSignIn().signOut();
        _snackError('Esta conta é de um tutor. Use o app VetVem.');
        return;
      }
      if (doc.data()?['blocked'] == true) {
        await _firebase.signOut();
        await GoogleSignIn().signOut();
        _snackError('Conta bloqueada. Entre em contato com o suporte.');
        return;
      }
      if (!await TermsView.ensureAccepted()) {
        await _firebase.signOut();
        await GoogleSignIn().signOut();
        _snackError('É necessário aceitar os Termos de Uso para usar o app.');
        return;
      }

      // Primeiro login — cria o perfil de profissional. Checa 'role' (não
      // doc.exists) porque um doc parcial pode já existir sem perfil
      // completo (ex.: gate de termos gravou algo antes de o login terminar).
      if (doc.data()?['role'] == null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'role': 'professional',
          'accountStatus': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
          'platform': Platform.isIOS ? 'ios' : 'android',
        }, SetOptions(merge: true));
        _analytics.logSignUp('google');
      }

      _analytics.logLogin('google');
      await ProfileGate.goNext();
    } catch (_) {
      _snackError('Não foi possível entrar com Google. Tente novamente.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithApple() async {
    isLoading.value = true;
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
        rawNonce: rawNonce,
      );

      final userCredential = await _firebase.signInWithCredential(oauthCredential);
      final user = userCredential.user!;

      // A Apple só envia o nome no primeiro login — salva se disponível
      final appleName = [
        appleCredential.givenName,
        appleCredential.familyName,
      ].where((s) => s != null && s.isNotEmpty).join(' ');
      if (appleName.isNotEmpty && (user.displayName ?? '').isEmpty) {
        await user.updateDisplayName(appleName);
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      // Bloqueia tutores tentando logar aqui
      if (doc.exists && doc.data()?['role'] == 'tutor') {
        await _firebase.signOut();
        _snackError('Esta conta é de um tutor. Use o app VetVem.');
        return;
      }
      if (doc.data()?['blocked'] == true) {
        await _firebase.signOut();
        _snackError('Conta bloqueada. Entre em contato com o suporte.');
        return;
      }
      if (!await TermsView.ensureAccepted()) {
        await _firebase.signOut();
        _snackError('É necessário aceitar os Termos de Uso para usar o app.');
        return;
      }

      // Primeiro login — cria o perfil de profissional. Checa 'role' (não
      // doc.exists) porque um doc parcial pode já existir sem perfil
      // completo (ex.: gate de termos gravou algo antes de o login terminar).
      if (doc.data()?['role'] == null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': user.displayName ?? appleName,
          'email': user.email ?? '',
          'role': 'professional',
          'accountStatus': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
          'platform': Platform.isIOS ? 'ios' : 'android',
        }, SetOptions(merge: true));
        _analytics.logSignUp('apple');
      }

      _analytics.logLogin('apple');
      await ProfileGate.goNext();
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code != AuthorizationErrorCode.canceled) {
        _snackError('Não foi possível entrar com Apple. Tente novamente.');
      }
    } catch (_) {
      _snackError('Não foi possível entrar com Apple. Tente novamente.');
    } finally {
      isLoading.value = false;
    }
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)])
        .join();
  }

  String _sha256ofString(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  String _mapError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'network-request-failed':
        return 'Sem conexão. Verifique sua internet.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde alguns minutos.';
      default:
        return 'Ocorreu um erro. Tente novamente.';
    }
  }

  void _snackWarn(String message) =>
      vvSnack('Atenção', message, kind: VvSnackKind.attention);

  void _snackError(String message) =>
      vvSnack('Erro', message, kind: VvSnackKind.error);

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
