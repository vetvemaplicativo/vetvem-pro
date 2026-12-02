import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../theme/vv2/vv2_tokens.dart';
import '../../../theme/vv2/vv_icons.dart';
import '../../../widgets/vv_buttons.dart';
import '../../../widgets/vv_page.dart';
import 'login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: vvScreenTheme(context),
      child: Scaffold(
        backgroundColor: Vv2.canvas,
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Header azul
              Container(
                width: double.infinity,
                color: Vv2.brand,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        Vv2.gutter, 24, Vv2.gutter, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Vv2.brand,
                                borderRadius: BorderRadius.circular(10),
                                image: const DecorationImage(
                                  image: AssetImage('assets/icons/icon_dark.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text('VetVem Pro',
                                  style: Vv2.t(20, 28, 700, color: Vv2.onBrand)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Semantics(
                          header: true,
                          child: Text('Bem-vindo de volta!',
                              style: Vv2.t(26, 34, 800, color: Vv2.onBrand)),
                        ),
                        const SizedBox(height: 4),
                        Text('Entre para gerenciar seus atendimentos',
                            style: Vv2.t(15, 22, 500, color: Vv2.onBrand)),
                      ],
                    ),
                  ),
                ),
              ),

              // Formulário
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      Vv2.gutter, 24, Vv2.gutter, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Label('E-mail profissional'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: controller.emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: Vv2.t(16, 24, 500),
                        decoration: const InputDecoration(
                          hintText: 'seu@email.com',
                          prefixIcon: _FieldIcon(VvFn.email),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _Label('Senha'),
                      const SizedBox(height: 6),
                      Obx(() => TextField(
                            controller: controller.passwordCtrl,
                            obscureText: controller.obscure.value,
                            style: Vv2.t(16, 24, 500),
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              prefixIcon: const _FieldIcon(VvFn.lock),
                              suffixIcon: IconButton(
                                tooltip: controller.obscure.value
                                    ? 'Mostrar senha'
                                    : 'Ocultar senha',
                                icon: Icon(
                                  controller.obscure.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: Vv2.outline,
                                  size: 22,
                                ),
                                onPressed: () => controller.obscure.toggle(),
                              ),
                            ),
                          )),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: controller.forgotPassword,
                          style: TextButton.styleFrom(
                              minimumSize: const Size(0, Vv2.tapMin)),
                          child: Text('Esqueci minha senha',
                              style: Vv2.t(14, 20, 600, color: Vv2.primary)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Obx(() => VvPillButton(
                            label: 'Entrar',
                            loading: controller.isLoading.value,
                            onTap: controller.isLoading.value
                                ? null
                                : controller.login,
                          )),
                      const SizedBox(height: 20),
                      Row(children: [
                        const Expanded(child: Divider(color: Vv2.divider)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('ou',
                              style: Vv2.t(13, 18, 500,
                                  color: Vv2.textSecondary)),
                        ),
                        const Expanded(child: Divider(color: Vv2.divider)),
                      ]),
                      const SizedBox(height: 20),
                      Obx(() => VvPillButton(
                            label: 'Continuar com Google',
                            kind: VvPillKind.outlined,
                            leading: _GoogleLogo(),
                            onTap: controller.isLoading.value
                                ? null
                                : controller.loginWithGoogle,
                          )),
                      if (Platform.isIOS) ...[
                        const SizedBox(height: 12),
                        Obx(() => VvPillButton(
                              label: 'Continuar com Apple',
                              kind: VvPillKind.black,
                              leading: const Icon(Icons.apple,
                                  color: Colors.white, size: 22),
                              onTap: controller.isLoading.value
                                  ? null
                                  : controller.loginWithApple,
                            )),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Ainda não tem conta?',
                              style: Vv2.t(14, 20, 500,
                                  color: Vv2.textSecondary)),
                          TextButton(
                            onPressed: () => Get.toNamed(Routes.register),
                            style: TextButton.styleFrom(
                                minimumSize:
                                    const Size(Vv2.tapMin, Vv2.tapMin)),
                            child: Text('Cadastre-se',
                                style: Vv2.t(15, 20, 700, color: Vv2.primary)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: Vv2.t(14, 20, 600));
}

class _FieldIcon extends StatelessWidget {
  final VvFn fn;
  const _FieldIcon(this.fn);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(13),
      child: VvIcon(fn, size: 22, color: Vv2.outline));
}

class _GoogleLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final r = w / 2;

    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r),
        -2.35, 1.57, false,
        Paint()..color = const Color(0xFFEA4335)..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.22..strokeCap = StrokeCap.butt);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r),
        -0.78, 1.57, false,
        Paint()..color = const Color(0xFF34A853)..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.22..strokeCap = StrokeCap.butt);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r),
        0.79, 1.2, false,
        Paint()..color = const Color(0xFFFBBC05)..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.22..strokeCap = StrokeCap.butt);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r),
        1.99, 1.18, false,
        Paint()..color = const Color(0xFF4285F4)..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.22..strokeCap = StrokeCap.butt);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx, cy - h * 0.12, w * 0.5, h * 0.24),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF4285F4)..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_GoogleLogoPainter oldDelegate) => false;
}
