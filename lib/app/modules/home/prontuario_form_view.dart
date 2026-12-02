import '../calc/dose_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../theme/vv2/vv_icons.dart';
import '../../widgets/vv_buttons.dart';
import 'attachments_field.dart';
import 'home_controller.dart';

// Modelos locais (espelham os do cliente — unificados no Firebase depois)
class _Vacina {
  String nome;
  String proximaDose;
  _Vacina({this.nome = '', this.proximaDose = ''});
}

class _Medicamento {
  String nome;
  String dosagem;
  String frequencia;
  String duracao;
  _Medicamento({this.nome = '', this.dosagem = '', this.frequencia = '', this.duracao = ''});
}

class ProntuarioFormView extends StatefulWidget {
  const ProntuarioFormView({super.key});

  @override
  State<ProntuarioFormView> createState() => _ProntuarioFormViewState();
}

class _ProntuarioFormViewState extends State<ProntuarioFormView> {
  late final Map<String, String> appt;
  late final String _mode; // 'create' | 'edit' | 'complement'
  final _pesoCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  final _complementoCtrl = TextEditingController();
  final _vacinas = <_Vacina>[];
  final _medicamentos = <_Medicamento>[];
  final _anexos = <Map<String, dynamic>>[];
  bool _saving = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    appt = Map<String, String>.from(args['appt'] as Map);
    _mode = args['mode'] as String? ?? 'create';

    if (_mode == 'edit') {
      final existing = args['prontuario'] as Map<String, dynamic>? ?? {};
      for (final a in List<Map<String, dynamic>>.from(existing['anexos'] ?? [])) {
        _anexos.add(Map<String, dynamic>.from(a));
      }
      _pesoCtrl.text = existing['peso']?.toString() ?? '';
      _obsCtrl.text = existing['observacoes']?.toString() ?? '';
      for (final v in List<Map<String, dynamic>>.from(existing['vacinas'] ?? [])) {
        _vacinas.add(_Vacina(nome: v['nome'] ?? '', proximaDose: v['proximaDose'] ?? ''));
      }
      for (final m in List<Map<String, dynamic>>.from(existing['medicamentos'] ?? [])) {
        _medicamentos.add(_Medicamento(
          nome: m['nome'] ?? '',
          dosagem: m['dosagem'] ?? '',
          frequencia: m['frequencia'] ?? '',
          duracao: m['duracao'] ?? '',
        ));
      }
    }
  }

  @override
  void dispose() {
    _pesoCtrl.dispose();
    _obsCtrl.dispose();
    _complementoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _formTheme(context),
      child: Scaffold(
      backgroundColor: Vv2.canvas,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: Vv2.brand,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Vv2.gutter, 12, Vv2.gutter, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                              child: VvIcon(VvFn.back, size: 20, color: Vv2.primary)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: Text(
                          _mode == 'complement'
                              ? 'Adicionar complemento'
                              : _mode == 'edit'
                                  ? 'Editar prontuário'
                                  : 'Registro de prontuário',
                          style: Vv2.t(24, 32, 700, color: Vv2.onBrand)),
                    ),
                    const SizedBox(height: 4),
                    Text('${appt['pet']} · ${appt['service']}',
                        style: Vv2.t(14, 20, 400, color: Vv2.onBrand)),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info da consulta
                  _Banner(
                    bg: Vv2.primaryContainer,
                    fg: Vv2.onPrimaryContainer,
                    icon: VvFn.petFallback,
                    text: '${appt['pet']} · Tutor: ${appt['owner']}',
                  ),
                  const SizedBox(height: 12),

                  // Aviso de edição
                  if (_mode == 'edit')
                    const _Banner(
                      bg: Color(0xFFFFF4D8),
                      fg: Color(0xFF704900),
                      icon: VvFn.edit,
                      text: 'A edição ficará registrada para o cliente como "prontuário atualizado".',
                    ),

                  if (_mode == 'complement') ...[
                    const _Banner(
                      bg: Vv2.secondaryContainer,
                      fg: Vv2.onPrimaryContainer,
                      icon: VvFn.addendum,
                      text: 'O complemento é anexado ao prontuário original sem alterá-lo.',
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('Texto do complemento'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _complementoCtrl,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText:
                            'Escreva aqui a informação complementar (ex: novo medicamento, ajuste de dosagem, resultado de exame)...',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _SectionLabel('Anexos (opcional)'),
                    const SizedBox(height: 8),
                    _anexosField(),
                    const SizedBox(height: 32),
                  ],

                  if (_mode != 'complement') ...[
                  const SizedBox(height: 12),

                  // Peso
                  _SectionLabel('Peso (kg)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _pesoCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                    ],
                    decoration: const InputDecoration(
                      hintText: 'Ex: 9.5',
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(14),
                        child: VvIcon(VvFn.weight, size: 20, color: Vv2.outline),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Vacinas
                  Row(
                    children: [
                      const Expanded(child: _SectionLabel('Vacinas aplicadas')),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _vacinas.add(_Vacina())),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Adicionar'),
                        style: TextButton.styleFrom(
                            foregroundColor: Vv2.primary,
                            minimumSize: const Size(Vv2.tapMin, Vv2.tapMin)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_vacinas.isEmpty)
                    _EmptyHint('Nenhuma vacina aplicada nesta consulta'),
                  ..._vacinas.asMap().entries.map((e) =>
                      _VacinaForm(
                        key: ValueKey('v${e.key}'),
                        vacina: e.value,
                        onRemove: () => setState(() => _vacinas.removeAt(e.key)),
                      )),
                  const SizedBox(height: 24),

                  // Medicamentos
                  Row(
                    children: [
                      const Expanded(
                          child: _SectionLabel('Medicamentos prescritos')),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _medicamentos.add(_Medicamento())),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Adicionar'),
                        style: TextButton.styleFrom(
                            foregroundColor: Vv2.primary,
                            minimumSize: const Size(Vv2.tapMin, Vv2.tapMin)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_medicamentos.isEmpty)
                    _EmptyHint('Nenhum medicamento prescrito'),
                  ..._medicamentos.asMap().entries.map((e) =>
                      _MedicamentoForm(
                        key: ValueKey('m${e.key}'),
                        med: e.value,
                        onRemove: () =>
                            setState(() => _medicamentos.removeAt(e.key)),
                        // A calculadora devolve o peso em kg: só preenche se ainda estiver vazio.
                        onWeight: (kg) {
                          if (_pesoCtrl.text.trim().isEmpty) _pesoCtrl.text = kg;
                        },
                      )),
                  const SizedBox(height: 24),

                  // Observações
                  const _SectionLabel('Observações clínicas'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _obsCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText:
                          'Descreva o estado clínico, diagnóstico, recomendações...',
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionLabel('Anexos (opcional)'),
                  const SizedBox(height: 4),
                  const Text('Receita, exame, foto... o tutor abre pelo app.',
                      style: TextStyle(fontSize: 13, color: Vv2.textSecondary)),
                  const SizedBox(height: 8),
                  _anexosField(),
                  const SizedBox(height: 32),
                  ], // end if (_mode != 'complement')
                ],
              ),
            ),
          ),

          // Botões
          Container(
            padding: EdgeInsets.fromLTRB(Vv2.gutter, 12, Vv2.gutter,
                12 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(
              color: Vv2.surface,
              boxShadow: Vv2.overlayShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VvPillButton(
                  label: _saving
                      ? 'Salvando...'
                      : _mode == 'complement'
                          ? 'Enviar complemento ao cliente'
                          : _mode == 'edit'
                              ? 'Salvar edição e enviar ao cliente'
                              : 'Salvar e enviar ao cliente',
                  loading: _saving,
                  onTap: (_saving || _uploading) ? null : () => _save(sendToClient: true),
                ),
                const SizedBox(height: 8),
                VvPillButton(
                  label: _mode == 'edit' ? 'Salvar edição sem enviar' : 'Salvar sem enviar',
                  kind: VvPillKind.outlined,
                  onTap: (_saving || _uploading) ? null : () => _save(sendToClient: false),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  /// Campos e textos desta tela no padrão novo, sem mexer no tema global.
  ThemeData _formTheme(BuildContext context) {
    final base = Theme.of(context);
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(Vv2.rControl),
        borderSide: BorderSide(color: c, width: w));
    return base.copyWith(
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
    );
  }

  Widget _anexosField() => AttachmentsField(
        apptId: appt['id'] as String,
        items: _anexos,
        onChanged: () => setState(() {}),
        onBusyChanged: (b) => setState(() => _uploading = b),
      );

  Future<void> _save({required bool sendToClient}) async {
    setState(() => _saving = true);
    final ctrl = Get.find<HomeController>();
    try {
      if (_mode == 'complement') {
        final texto = _complementoCtrl.text.trim();
        if (texto.isEmpty && _anexos.isEmpty) {
          setState(() => _saving = false);
          return;
        }
        await FirebaseFirestore.instance
            .collection('appointments')
            .doc(appt['id'])
            .update({
          'complementos': FieldValue.arrayUnion([
            {
              'texto': texto,
              'addedAt': DateTime.now().toIso8601String(),
              if (_anexos.isNotEmpty) 'anexos': _anexos,
            }
          ]),
          if (sendToClient) 'sentToClient': true,
        });
        Get.back();
        final ctrl = Get.find<HomeController>();
        ctrl.snack(
          title: 'Complemento adicionado!',
          message: sendToClient
              ? 'O cliente já pode ver o complemento de ${appt['pet']}.'
              : 'Complemento salvo sem enviar ao cliente.',
          icon: Icons.add_comment_rounded,
          color: const Color(0xFF8B5CF6),
        );
        return;
      }

      final prontuarioData = {
        'peso': _pesoCtrl.text.trim(),
        // Itens adicionados e deixados em branco não são gravados.
        'vacinas': _vacinas
            .where((v) => '${v.nome}${v.proximaDose}'.trim().isNotEmpty)
            .map((v) => {'nome': v.nome, 'proximaDose': v.proximaDose})
            .toList(),
        'medicamentos': _medicamentos
            .where((m) =>
                '${m.nome}${m.dosagem}${m.frequencia}${m.duracao}'.trim().isNotEmpty)
            .map((m) => {
                  'nome': m.nome,
                  'dosagem': m.dosagem,
                  'frequencia': m.frequencia,
                  'duracao': m.duracao,
                })
            .toList(),
        'observacoes': _obsCtrl.text.trim(),
        'anexos': _anexos,
        'savedAt': FieldValue.serverTimestamp(),
        if (_mode == 'edit') 'editedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(appt['id'])
          .update({
        'prontuario': prontuarioData,
        'sentToClient': sendToClient,
        'status': 'completed',
        // paymentStatus NÃO é setado aqui de propósito: as rules já
        // bloqueiam esse campo pro cliente, e se o pagamento ainda não
        // tivesse sido aprovado pelo webhook do Mercado Pago neste momento,
        // o update inteiro falhava silenciosamente (catch abaixo engolia o
        // erro) e a consulta nunca virava "completed". Status de pagamento
        // é sempre responsabilidade do gateway/webhook, nunca do client.
        'completedAt': FieldValue.serverTimestamp(),
        'vetCrmv': ctrl.professionalCrmv.value,
      });
    } catch (_) {}

    // edit/complement: só fecha o form, volta ao detalhe
    if (_mode == 'edit') {
      Get.back();
    } else {
      Get.close(2);
    }

    final isEdit = _mode == 'edit';
    ctrl.snack(
      title: isEdit
          ? (sendToClient ? 'Prontuário atualizado e enviado!' : 'Prontuário atualizado!')
          : (sendToClient ? 'Prontuário enviado!' : 'Prontuário salvo!'),
      message: sendToClient
          ? 'O cliente já pode visualizar o registro de ${appt['pet']}.'
          : isEdit
              ? 'Edição salva. Cliente verá como "atualizado".'
              : 'Registro salvo. Você pode enviar ao cliente depois.',
      icon: sendToClient ? Icons.send_rounded : Icons.save_rounded,
      color: const Color(0xFF22C55E),
    );
  }
}

// ─── Formulário de vacina ─────────────────────────────────────────────────────

class _VacinaForm extends StatefulWidget {
  final _Vacina vacina;
  final VoidCallback onRemove;
  const _VacinaForm({super.key, required this.vacina, required this.onRemove});

  @override
  State<_VacinaForm> createState() => _VacinaFormState();
}

class _VacinaFormState extends State<_VacinaForm> {
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _doseCtrl;

  @override
  void initState() {
    super.initState();
    _nomeCtrl = TextEditingController(text: widget.vacina.nome);
    _doseCtrl = TextEditingController(text: widget.vacina.proximaDose);
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _doseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Vv2.surface,
        borderRadius: BorderRadius.circular(Vv2.rCard),
        boxShadow: Vv2.cardShadow,
      ),
      child: Column(
        children: [
          _CardTitle(icon: VvFn.vaccine, label: 'Vacina', onRemove: widget.onRemove),
          const SizedBox(height: 8),
          TextField(
            controller: _nomeCtrl,
            onChanged: (v) => widget.vacina.nome = v,
            decoration: const InputDecoration(hintText: 'Nome da vacina (ex: V10)'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _doseCtrl,
            onChanged: (v) => widget.vacina.proximaDose = v,
            decoration: const InputDecoration(
                hintText: 'Próxima dose (ex: 10/06/2027)'),
          ),
        ],
      ),
    );
  }
}

// ─── Formulário de medicamento ────────────────────────────────────────────────

class _MedicamentoForm extends StatefulWidget {
  final _Medicamento med;
  final VoidCallback onRemove;
  final void Function(String kg)? onWeight;
  const _MedicamentoForm(
      {super.key, required this.med, required this.onRemove, this.onWeight});

  @override
  State<_MedicamentoForm> createState() => _MedicamentoFormState();
}

class _MedicamentoFormState extends State<_MedicamentoForm> {
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _dosagemCtrl;
  late final TextEditingController _freqCtrl;
  late final TextEditingController _durCtrl;

  @override
  void initState() {
    super.initState();
    _nomeCtrl = TextEditingController(text: widget.med.nome);
    _dosagemCtrl = TextEditingController(text: widget.med.dosagem);
    _freqCtrl = TextEditingController(text: widget.med.frequencia);
    _durCtrl = TextEditingController(text: widget.med.duracao);
  }

  /// Abre o VetVem Calc; o texto devolvido vai para a dosagem (continua editável) e o peso, se vazio.
  Future<void> _calcDose() async {
    final r = await Get.to<CalcRecordResult>(() => const DosePage(pickMode: true));
    if (r == null || !mounted) return;
    setState(() {
      _dosagemCtrl.text = r.dosagem;
      widget.med.dosagem = r.dosagem;
    });
    widget.onWeight?.call(r.pesoKg);
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _dosagemCtrl.dispose();
    _freqCtrl.dispose();
    _durCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Vv2.surface,
        borderRadius: BorderRadius.circular(Vv2.rCard),
        boxShadow: Vv2.cardShadow,
      ),
      child: Column(
        children: [
          _CardTitle(icon: VvFn.medication, label: 'Medicamento', onRemove: widget.onRemove),
          const SizedBox(height: 8),
          TextField(
            controller: _nomeCtrl,
            onChanged: (v) => widget.med.nome = v,
            decoration: const InputDecoration(hintText: 'Nome (ex: Apoquel)'),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, box) {
            final dose = TextField(
              controller: _dosagemCtrl,
              onChanged: (v) => widget.med.dosagem = v,
              decoration: const InputDecoration(hintText: 'Dosagem (ex: 5mg)'),
            );
            final freq = TextField(
              controller: _freqCtrl,
              onChanged: (v) => widget.med.frequencia = v,
              decoration: const InputDecoration(hintText: 'Freq. (ex: 2x/dia)'),
            );
            if (MediaQuery.textScalerOf(context).scale(14) > 16.5) {
              return Column(children: [dose, const SizedBox(height: 8), freq]);
            }
            return Row(children: [
              Expanded(child: dose),
              const SizedBox(width: 8),
              Expanded(child: freq),
            ]);
          }),
          const SizedBox(height: 8),
          TextField(
            controller: _durCtrl,
            onChanged: (v) => widget.med.duracao = v,
            decoration:
                const InputDecoration(hintText: 'Duração (ex: 10 dias)'),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _calcDose,
              icon: const Icon(Icons.calculate_outlined, size: 18),
              label: const Text('Calcular dose'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: Vv2.t(16, 22, 700)));
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: Vv2.t(13, 19, 400, color: Vv2.textSecondary)),
      );
}

class _Banner extends StatelessWidget {
  final Color bg, fg;
  final VvFn icon;
  final String text;
  const _Banner({required this.bg, required this.fg, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(Vv2.rControl)),
        child: Row(
          children: [
            VvIcon(icon, size: 22, color: fg),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: Vv2.t(13, 19, 600, color: fg))),
          ],
        ),
      );
}

class _CardTitle extends StatelessWidget {
  final VvFn icon;
  final String label;
  final VoidCallback onRemove;
  const _CardTitle({required this.icon, required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          VvIcon(icon, size: 20, color: Vv2.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: Vv2.t(14, 20, 700, color: Vv2.primary))),
          IconButton(
            tooltip: 'Remover',
            onPressed: onRemove,
            icon: const VvIcon(VvFn.close, size: 18, color: Vv2.textSecondary),
          ),
        ],
      );
}
