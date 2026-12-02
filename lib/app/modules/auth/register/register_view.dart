import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../theme/vv2/vv2_tokens.dart';
import '../../../theme/vv2/vv_icons.dart';
import '../../../widgets/vv_buttons.dart';
import '../../../widgets/vv_chip.dart';
import '../../../widgets/vv_page.dart';
import '../../../widgets/vv_sheet.dart';
import '../../terms/terms_content.dart';
import 'register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    // O "voltar" do Android faz o mesmo que a seta: retorna um passo.
    void goBack() => c.currentStep.value > 0
        ? c.prevStep()
        : (c.isSocial.value ? c.cancelSocial() : Get.back());
    return Obx(() => PopScope(
      canPop: c.currentStep.value == 0 && !c.isSocial.value,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goBack();
      },
      child: Theme(
      data: vvScreenTheme(context),
      child: Scaffold(
      backgroundColor: Vv2.canvas,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Vv2.brand,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    Vv2.gutter, 12, Vv2.gutter, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      button: true,
                      label: 'Voltar',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: goBack,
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
                    Obx(() => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Passo ${c.currentStep.value + 1} de ${RegisterController.totalSteps}',
                              style: Vv2.t(13, 18, 600, color: Vv2.onBrand),
                            ),
                            const SizedBox(height: 2),
                            Semantics(
                              header: true,
                              child: Text(
                                _stepTitle(c.currentStep.value),
                                style: Vv2.t(24, 32, 700, color: Vv2.onBrand),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (c.currentStep.value + 1) /
                                    RegisterController.totalSteps,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.3),
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              switch (c.currentStep.value) {
                case 0: return _Step1(c: c);
                case 1: return _Step2(c: c);
                case 2: return _Step3(c: c);
                case 3: return _Step4(c: c);
                case 4: return _Step5(c: c);
                default: return const SizedBox();
              }
            }),
          ),
        ],
      ),
      ),
    )));
  }

  String _stepTitle(int step) => const [
        'Dados pessoais',
        'Dados profissionais',
        'Seus serviços',
        'Disponibilidade',
        'Documentos',
      ][step];
}

// ─── Step 1 ───────────────────────────────────────────────────────────────────

class _Step1 extends StatelessWidget {
  final RegisterController c;
  const _Step1({required this.c});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      onNext: c.nextStep,
      buttonLabel: 'Continuar',
      child: Column(
        children: [
          _Field(ctrl: c.nameCtrl, label: 'Nome completo *',
              hint: 'Seu nome', icon: Icons.person_outline),
          const SizedBox(height: 14),
          _Field(
              ctrl: c.cpfCtrl,
              label: 'CPF *',
              hint: '000.000.000-00',
              icon: Icons.badge_outlined,
              keyboard: TextInputType.number,
              formatters: [_MaskFormatter('999.999.999-99')]),
          const SizedBox(height: 14),
          if (!c.isSocial.value) ...[
            _Field(ctrl: c.emailCtrl, label: 'E-mail *',
                hint: 'seu@email.com', icon: Icons.email_outlined,
                keyboard: TextInputType.emailAddress),
            const SizedBox(height: 14),
          ],
          _Field(
              ctrl: c.phoneCtrl,
              label: 'Celular (WhatsApp) *',
              hint: '(21) 9 9999-9999',
              icon: Icons.phone_outlined,
              keyboard: TextInputType.phone,
              formatters: [_MaskFormatter('(99) 9 9999-9999')]),
          const SizedBox(height: 14),
          if (!c.isSocial.value)
          Obx(() => _Field(
                ctrl: c.passwordCtrl,
                label: 'Senha *',
                hint: 'Mínimo 6 caracteres',
                icon: Icons.lock_outline,
                obscure: c.obscure.value,
                suffixIcon: IconButton(
                  tooltip:
                      c.obscure.value ? 'Mostrar senha' : 'Ocultar senha',
                  icon: Icon(
                    c.obscure.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Vv2.outline, size: 22,
                  ),
                  onPressed: () => c.obscure.toggle(),
                ),
              )),
        ],
      ),
    );
  }
}

// ─── Step 2 — Multi-categoria ─────────────────────────────────────────────────

class _Step2 extends StatelessWidget {
  final RegisterController c;
  const _Step2({required this.c});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      onNext: c.nextStep,
      buttonLabel: 'Continuar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Categorias * (selecione uma ou mais)'),
          const SizedBox(height: 10),
          Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: c.categories
                    .map((cat) => VvSelectChip(
                          label: cat,
                          selected: c.selectedCategories.contains(cat),
                          onTap: () => c.toggleCategory(cat),
                        ))
                    .toList(),
              )),
          const SizedBox(height: 8),
          Obx(() => c.selectedCategories.isEmpty
              ? const SizedBox()
              : const _Note(
                  'Serviços padrão serão pré-carregados no próximo passo.')),
          const SizedBox(height: 20),
          const _SectionLabel('Espécies atendidas * (selecione uma ou mais)'),
          const SizedBox(height: 10),
          Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: c.allSpecies.map((sp) {
                  final (key, emoji, label) = sp;
                  return VvSelectChip(
                    label: '$emoji $label',
                    selected: c.selectedSpecies.contains(key),
                    onTap: () => c.toggleSpecies(key),
                  );
                }).toList(),
              )),
          const SizedBox(height: 20),
          _Field(ctrl: c.crmvCtrl,
              label: 'CRMV / Certificação',
              hint: 'Ex: CRMV-RJ 12345 ou Cert. 4456',
              icon: Icons.badge_outlined),
          const SizedBox(height: 14),
          _MultilineField(
              ctrl: c.bioCtrl,
              label: 'Mini bio',
              hint: 'Conte um pouco sobre sua experiência...'),
        ],
      ),
    );
  }
}

// ─── Step 3 — Serviços editáveis ─────────────────────────────────────────────

class _Step3 extends StatelessWidget {
  final RegisterController c;
  const _Step3({required this.c});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      onNext: c.nextStep,
      buttonLabel: 'Continuar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            if (c.services.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: vvCard(),
                child: Text('Nenhum serviço. Adicione abaixo.',
                    textAlign: TextAlign.center,
                    style: Vv2.t(14, 20, 400, color: Vv2.textSecondary)),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Edite os serviços conforme necessário:',
                    style: Vv2.t(14, 20, 600, color: Vv2.textSecondary)),
                const SizedBox(height: 10),
                ...c.services.asMap().entries.map((e) =>
                    _ServiceEditCard(
                        index: e.key,
                        service: e.value,
                        controller: c)),
              ],
            );
          }),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: vvCard(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionLabel('Adicionar serviço personalizado'),
                const SizedBox(height: 12),
                _Field(ctrl: c.serviceNameCtrl,
                    label: 'Nome do serviço',
                    hint: 'Ex: Consulta domiciliar',
                    icon: Icons.add_circle_outline),
                const SizedBox(height: 10),
                Builder(builder: (context) {
                  final price = _Field(
                      ctrl: c.servicePriceCtrl,
                      label: 'Preço (R\$)',
                      hint: '0',
                      icon: Icons.attach_money,
                      keyboard: TextInputType.number);
                  final unit = Obx(() => _DropdownField(
                        value: c.serviceUnit.value,
                        items: RegisterController.units,
                        onChanged: (v) =>
                            c.serviceUnit.value = v ?? 'consulta',
                      ));
                  if (MediaQuery.textScalerOf(context).scale(14) > 16.5) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [price, const SizedBox(height: 10), unit],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: price),
                      const SizedBox(width: 10),
                      Expanded(child: unit),
                    ],
                  );
                }),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: c.addService,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Adicionar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceEditCard extends StatefulWidget {
  final int index;
  final Map<String, String> service;
  final RegisterController controller;
  const _ServiceEditCard(
      {required this.index,
      required this.service,
      required this.controller});

  @override
  State<_ServiceEditCard> createState() => _ServiceEditCardState();
}

class _ServiceEditCardState extends State<_ServiceEditCard> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.service['name']);
    _priceCtrl = TextEditingController(text: widget.service['price']);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: vvCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  onChanged: (v) =>
                      widget.controller.updateServiceName(widget.index, v),
                  style: Vv2.t(15, 20, 600),
                  decoration: const InputDecoration(isDense: true),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Remover serviço',
                icon: const VvIcon(VvFn.delete,
                    size: 22, color: Color(0xFF9B2424)),
                onPressed: () => widget.controller.removeService(widget.index),
                constraints: const BoxConstraints(
                    minWidth: Vv2.tapMin, minHeight: Vv2.tapMin),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('R\$ ', style: Vv2.t(14, 20, 700, color: Vv2.primary)),
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  onChanged: (v) =>
                      widget.controller.updateServicePrice(widget.index, v),
                  keyboardType: TextInputType.number,
                  style: Vv2.t(15, 20, 700, color: Vv2.primary),
                  decoration: const InputDecoration(isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text('/ ${widget.service['unit'] ?? 'serviço'}',
                    style: Vv2.t(13, 18, 500, color: Vv2.textSecondary)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Step 4 — Disponibilidade ─────────────────────────────────────────────────

class _Step4 extends StatelessWidget {
  final RegisterController c;
  const _Step4({required this.c});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      onNext: c.nextStep,
      buttonLabel: 'Finalizar cadastro',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Dias disponíveis *'),
          const SizedBox(height: 10),
          Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: RegisterController.allDays
                    .map((day) => VvSelectChip(
                          label: day,
                          selected: c.selectedDays.contains(day),
                          onTap: () => c.toggleDay(day),
                        ))
                    .toList(),
              )),
          const SizedBox(height: 24),
          const _SectionLabel('Horários disponíveis *'),
          const SizedBox(height: 10),
          ...RegisterController.periods.map((period) {
            final (label, times) = period;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Vv2.t(13, 18, 600, color: Vv2.textSecondary)),
                const SizedBox(height: 8),
                Obx(() => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: times
                          .map((t) => VvSelectChip(
                                label: t,
                                selected: c.availableTimes.contains(t),
                                onTap: () => c.toggleTime(t),
                              ))
                          .toList(),
                    )),
                const SizedBox(height: 16),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ─── Step 5 — Documentos ─────────────────────────────────────────────────

class _Step5 extends StatelessWidget {
  final RegisterController c;
  const _Step5({required this.c});

  @override
  Widget build(BuildContext context) {
    return _StepScaffold(
      onNext: c.nextStep,
      buttonLabel: 'Concluir cadastro',
      submitting: c.isSubmitting,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chave PIX
          const _SectionLabel('Chave PIX para recebimento *'),
          const SizedBox(height: 6),
          const _Note(
              'O app usará esta chave para repassar seus pagamentos em D+2 após cada consulta concluída.',
              bg: Vv2.successBg,
              fg: Vv2.successFg),
          const SizedBox(height: 12),
          Obx(() => _DropdownField(
                value: c.pixKeyType.value,
                items: RegisterController.pixKeyTypes,
                onChanged: (v) => c.pixKeyType.value = v ?? 'CPF',
                label: 'Tipo de chave',
              )),
          const SizedBox(height: 10),
          Obx(() => _Field(
                ctrl: c.pixKeyCtrl,
                label: 'Chave PIX',
                hint: c.pixKeyType.value == 'CPF'
                    ? '000.000.000-00'
                    : c.pixKeyType.value == 'CNPJ'
                        ? '00.000.000/0001-00'
                        : c.pixKeyType.value == 'Celular'
                            ? '(21) 9 9999-9999'
                            : c.pixKeyType.value == 'E-mail'
                                ? 'seu@email.com'
                                : 'Chave aleatória',
                icon: Icons.pix_rounded,
                keyboard: c.pixKeyType.value == 'Celular'
                    ? TextInputType.phone
                    : c.pixKeyType.value == 'E-mail'
                        ? TextInputType.emailAddress
                        : TextInputType.text,
              )),

          const SizedBox(height: 28),

          // Documentos
          const _SectionLabel('Documentos'),
          const SizedBox(height: 6),
          const _Note(
              'Envie os dois documentos abaixo. Sua conta ficará pendente até a análise (até 24h).',
              bg: Color(0xFFFFF4D8),
              fg: Color(0xFF704900)),
          const SizedBox(height: 14),

          Obx(() => _DocUploadCard(
                icon: Icons.badge_outlined,
                title: 'Identidade (RG ou CNH)',
                subtitle: 'Foto legível dos dois lados',
                uploaded: c.docIdentityUploaded.value,
                onTap: () => _showDocSourceSheet(context, c, 'rg'),
              )),
          const SizedBox(height: 10),
          Obx(() => _DocUploadCard(
                icon: Icons.workspace_premium_outlined,
                title: 'CRMV / Certificação',
                subtitle: 'Comprovante do registro profissional',
                uploaded: c.docCrmvUploaded.value,
                onTap: () => _showDocSourceSheet(context, c, 'crmv'),
              )),
          const SizedBox(height: 8),
          const Text(
            'Os dois documentos são obrigatórios para criar a conta.',
            style: TextStyle(fontSize: 13, color: Vv2.textSecondary),
            textAlign: TextAlign.center,
          ),

          if (!c.isSocial.value) ...[
          const SizedBox(height: 28),

          // ─── Termos de Uso ───────────────────────────────────────
          const _SectionLabel('Termos de Uso'),
          const SizedBox(height: 10),
          Container(
            height: 240,
            padding: const EdgeInsets.all(14),
            decoration: vvCard(),
            child: SingleChildScrollView(
              child: Text(termsText, style: Vv2.t(13, 20, 400)),
            ),
          ),
          const SizedBox(height: 10),
          Obx(() => InkWell(
                borderRadius: BorderRadius.circular(Vv2.rControl),
                onTap: () => c.termsAccepted.toggle(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: Vv2.tapMin),
                  child: Row(
                    children: [
                      Checkbox(
                        value: c.termsAccepted.value,
                        onChanged: (_) => c.termsAccepted.toggle(),
                        activeColor: Vv2.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: Vv2.t(14, 20, 500),
                            children: [
                              const TextSpan(text: 'Li e aceito os '),
                              TextSpan(
                                text: 'Termos de Uso',
                                style: const TextStyle(
                                    color: Vv2.primary,
                                    decoration: TextDecoration.underline),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () => c.termsAccepted.toggle(),
                              ),
                              const TextSpan(text: ' do VetVem Pro.'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          ],
        ],
      ),
    );
  }
}


void _showDocSourceSheet(
    BuildContext context, RegisterController c, String docType) {
  showVvSheet<void>(
    context,
    (sheetCtx) {
      Widget option(String label, VvFn icon, ImageSource source) => VvInfoCard(
            label: label,
            leading: VvIcon(icon, size: 24, color: Vv2.primary),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              c.pickDocument(docType, source);
            },
          );
      return VvSheet(
        title: docType == 'rg'
            ? 'Identidade (RG ou CNH)'
            : 'CRMV / Certificação',
        children: [
          option('Câmera', VvFn.camera, ImageSource.camera),
          option('Galeria', VvFn.gallery, ImageSource.gallery),
        ],
      );
    },
  );
}

class _DocUploadCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool uploaded;
  final VoidCallback onTap;
  const _DocUploadCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.uploaded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(14) > 16.5;
    final chip = VvStatusChip(uploaded ? 'Enviado' : 'Enviar',
        kind: uploaded ? VvStatusKind.success : VvStatusKind.info);
    return Container(
      decoration: vvCard(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(Vv2.rCard),
          onTap: uploaded ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(uploaded ? Icons.check_circle_rounded : icon,
                    color: uploaded ? Vv2.successFg : Vv2.primary, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Vv2.t(15, 20, 600)),
                      Text(subtitle,
                          style: Vv2.t(13, 18, 400, color: Vv2.textSecondary)),
                      if (big) ...[const SizedBox(height: 8), chip],
                    ],
                  ),
                ),
                if (!big) ...[const SizedBox(width: 8), chip],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Helpers compartilhados ───────────────────────────────────────────────────

class _StepScaffold extends StatelessWidget {
  final Widget child;
  final VoidCallback onNext;
  final String buttonLabel;
  final RxBool? submitting;
  const _StepScaffold(
      {required this.child,
      required this.onNext,
      required this.buttonLabel,
      this.submitting});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                    Vv2.gutter, 20, Vv2.gutter, 20),
                child: child)),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Vv2.gutter, 4, Vv2.gutter, 16),
            child: SizedBox(
              width: double.infinity,
              child: submitting == null
                  ? VvPillButton(label: buttonLabel, onTap: onNext)
                  : Obx(() => VvPillButton(
                        label: buttonLabel,
                        loading: submitting!.value,
                        onTap: submitting!.value ? null : onNext,
                      )),
            ),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const _Note(this.text,
      {this.bg = Vv2.primaryContainer, this.fg = Vv2.onPrimaryContainer});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(Vv2.rControl)),
        child: Text(text, style: Vv2.t(13, 19, 500, color: fg)),
      );
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: Vv2.t(15, 22, 700));
}

class _MaskFormatter extends TextInputFormatter {
  final String mask;
  _MaskFormatter(this.mask);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final result = StringBuffer();
    var di = 0;
    for (var i = 0; i < mask.length && di < digits.length; i++) {
      if (mask[i] == '9') {
        result.write(digits[di++]);
      } else {
        result.write(mask[i]);
        if (mask[i] == digits[di]) di++;
      }
    }
    final text = result.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint;
  final IconData icon;
  final TextInputType keyboard;
  final bool obscure;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? formatters;

  const _Field({
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboard = TextInputType.text,
    this.obscure = false,
    this.suffixIcon,
    this.formatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Vv2.t(14, 20, 600)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboard,
          obscureText: obscure,
          inputFormatters: formatters,
          style: Vv2.t(16, 24, 500),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Vv2.outline, size: 22),
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

class _MultilineField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label, hint;
  const _MultilineField(
      {required this.ctrl, required this.label, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Vv2.t(14, 20, 600)),
        const SizedBox(height: 6),
        TextField(
            controller: ctrl,
            maxLines: 3,
            style: Vv2.t(16, 24, 500),
            decoration: InputDecoration(hintText: hint, hintMaxLines: 3)),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String value;
  final List<String> items;
  final void Function(String?) onChanged;
  final String label;
  const _DropdownField(
      {required this.value,
      required this.items,
      required this.onChanged,
      this.label = 'Unidade'});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Vv2.t(14, 20, 600)),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: Vv2.fieldMin),
          decoration: BoxDecoration(
            color: Vv2.surface,
            borderRadius: BorderRadius.circular(Vv2.rControl),
            border: Border.all(color: Vv2.divider),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              itemHeight: null,
              style: Vv2.t(15, 20, 500),
              items: items
                  .map((u) => DropdownMenuItem(
                      value: u,
                      child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Text(u))))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
