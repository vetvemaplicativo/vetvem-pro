import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../theme/vv2/vv_icons.dart';
import '../../widgets/vv_buttons.dart';
import '../../widgets/vv_sheet.dart';
import 'home_controller.dart';

/// Pode sugerir outros horários? Só pedidos feitos no app novo do tutor
/// (canChooseTimes), nunca os do portal, e uma vez por pedido.
bool canSuggestTimes(Map<String, String> appt) =>
    appt['canChooseTimes'] == '1' &&
    appt['bookingOrigin'] != 'portal_web' &&
    (appt['proposalStatus'] ?? '').isEmpty;

/// Tempo que resta para o profissional responder (negativo = esgotado).
/// Mesmo critério do detalhe e do servidor (expireUnanswered): responseDeadline
/// (pedido redirecionado) ou 3 h a partir do pagamento aprovado/criação.
/// Null quando não há como calcular ou quando a vez é do tutor.
Duration? pendingTimeLeft(Map<String, String> appt) {
  if (appt['proposalStatus'] == 'awaiting_tutor') return null;
  final respMs = int.tryParse(appt['responseDeadline'] ?? '');
  if (respMs != null) {
    return Duration(milliseconds: respMs - DateTime.now().millisecondsSinceEpoch);
  }
  final paid = appt['paymentStatus'] == 'approved'
      ? DateTime.tryParse(appt['paymentUpdatedAt'] ?? '')
      : null;
  final created = paid ?? DateTime.tryParse(appt['createdAt'] ?? '');
  if (created == null) return null;
  return const Duration(minutes: 180) - DateTime.now().difference(created);
}

bool pendingExpired(Map<String, String> appt) {
  final left = pendingTimeLeft(appt);
  return left != null && left.inSeconds <= 0;
}

/// "2 h 25 min", "34 min" ou, no último minuto, "45 s".
String formatTimeLeft(Duration d) {
  final s = d.inSeconds;
  if (s <= 0) return '0 min';
  if (s < 60) return '$s s';
  final h = s ~/ 3600, m = (s % 3600) ~/ 60;
  return h > 0 ? '$h h ${m.toString().padLeft(2, '0')} min' : '$m min';
}

/// Respostas a um pedido pendente: Aceitar, Sugerir horários e Recusar.
/// Com sugestões já enviadas mostra o aviso de que o tutor está escolhendo;
/// com o prazo esgotado mostra "Prazo esgotado" (sem ações).
class PendingActions extends StatelessWidget {
  final Map<String, String> appt;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onSuggest;
  final bool busy;
  const PendingActions({
    super.key,
    required this.appt,
    required this.onAccept,
    required this.onReject,
    required this.onSuggest,
    this.busy = false,
  });

  String? get _deadlineLabel {
    final ms = int.tryParse(appt['proposalDeadline'] ?? '');
    if (ms == null) return null;
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)} às ${two(d.hour)}:${two(d.minute)}';
  }

  Widget _notice(Color bg, Color fg, VvFn icon, String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(Vv2.rControl)),
        child: Row(
          children: [
            VvIcon(icon, size: 22, color: fg),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: Vv2.t(13, 18, 600, color: fg))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (appt['proposalStatus'] == 'awaiting_tutor') {
      final until = _deadlineLabel;
      return _notice(
        const Color(0xFFFFF4D8),
        const Color(0xFF704900),
        VvFn.calendar,
        'Você sugeriu outros horários. Aguardando o tutor escolher'
        '${until != null ? ' (até $until)' : ''}.',
      );
    }
    if (pendingExpired(appt)) {
      return _notice(
        const Color(0xFFFDECEB),
        const Color(0xFF9B2424),
        VvFn.close,
        'Prazo esgotado. A solicitação foi recusada automaticamente por falta de resposta.',
      );
    }

    final suggest = canSuggestTimes(appt);
    final big = MediaQuery.textScalerOf(context).scale(14) > 16.5;
    final suggestBtn = VvPillButton(
      label: 'Sugerir horários',
      kind: VvPillKind.outlined,
      onTap: busy ? null : onSuggest,
    );
    final rejectBtn = VvPillButton(
      label: 'Recusar',
      kind: VvPillKind.dangerOutlined,
      onTap: busy ? null : onReject,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VvPillButton(
          label: busy ? 'Aceitando...' : 'Aceitar',
          loading: busy,
          onTap: busy ? null : onAccept,
        ),
        const SizedBox(height: 8),
        if (big) ...[
          if (suggest) ...[suggestBtn, const SizedBox(height: 8)],
          rejectBtn,
        ] else
          Row(
            children: [
              if (suggest) ...[
                Expanded(child: suggestBtn),
                const SizedBox(width: 8),
              ],
              Expanded(child: rejectBtn),
            ],
          ),
      ],
    );
  }
}

/// Confirmação de recusa em folha. Retorna true só quando o profissional confirma.
Future<bool> confirmReject(
  BuildContext context, {
  required bool relocatable,
  required String refundMessage,
}) =>
    vvConfirm(
      context,
      title: 'Recusar consulta?',
      message: relocatable
          ? 'Sua consulta será oferecida a outros profissionais que possam atender o tutor no mesmo dia e horário. Se nenhum puder, o valor é devolvido ao tutor.'
          : refundMessage,
      confirmLabel: 'Recusar',
      cancelLabel: 'Cancelar',
      destructive: true,
    );

/// Abre a folha de sugestão de até 3 horários. Retorna true se enviou.
Future<bool> showSuggestTimes(BuildContext context, Map<String, String> appt) async {
  final sent = await showVvSheet<bool>(context, (_) => _SuggestTimesSheet(appt: appt));
  return sent == true;
}

class _Slot {
  DateTime? date;
  TimeOfDay? time;
  DateTime? get at => date == null || time == null
      ? null
      : DateTime(date!.year, date!.month, date!.day, time!.hour, time!.minute);
}

class _SuggestTimesSheet extends StatefulWidget {
  final Map<String, String> appt;
  const _SuggestTimesSheet({required this.appt});

  @override
  State<_SuggestTimesSheet> createState() => _SuggestTimesSheetState();
}

class _SuggestTimesSheetState extends State<_SuggestTimesSheet> {
  final List<_Slot> _slots = [_Slot()];
  bool _sending = false;
  String? _error;

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _fmtDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';
  static String _fmtTime(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

  // Mesmas regras do servidor (para o aviso aparecer na hora, sem ida e volta).
  String? _validate() {
    final now = DateTime.now();
    final seen = <String>{};
    for (final s in _slots) {
      final at = s.at;
      if (at == null) return 'Preencha a data e o horário de todas as opções.';
      if (at.isBefore(now.add(const Duration(hours: 3)))) {
        return 'Sugira horários com pelo menos 3 horas de antecedência.';
      }
      final key = '${_fmtDate(at)} ${_fmtTime(s.time!)}';
      if (!seen.add(key)) return 'Há horários repetidos.';
      if (key == '${widget.appt['date']} ${widget.appt['time']}') {
        return 'Uma das opções é o mesmo horário que o tutor pediu.';
      }
    }
    return null;
  }

  static const _wd = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  static const _mo = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];

  // Largura dos botões de escolha acompanha o tamanho da fonte do aparelho.
  double _chipWidth(BuildContext c, double base) =>
      base * (MediaQuery.textScalerOf(c).scale(14) / 14).clamp(1.0, 1.4);

  // Escolha de data: botões dos próximos 14 dias (mais fácil que o calendário);
  // "Outra data" abre o calendário para datas mais distantes.
  Future<void> _pickDate(_Slot s) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = [for (var i = 0; i < 14; i++) today.add(Duration(days: i))];
    final picked = await showVvSheet<DateTime>(
      context,
      (ctx) => VvSheet(
        title: 'Escolha o dia',
        actions: [
          VvPillButton(
            label: 'Outra data',
            kind: VvPillKind.outlined,
            onTap: () async {
              final d = await showDatePicker(
                context: ctx,
                initialDate: s.date ?? today.add(const Duration(days: 1)),
                firstDate: today,
                lastDate: today.add(const Duration(days: 60)),
              );
              if (d != null && ctx.mounted) Navigator.of(ctx).pop(d);
            },
          ),
        ],
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in days)
                _ChoiceChip(
                  selected: s.date != null && DateUtils.isSameDay(s.date, d),
                  onTap: () => Navigator.of(ctx).pop(d),
                  width: _chipWidth(ctx, 76),
                  builder: (fg) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(d == today ? 'Hoje' : _wd[d.weekday - 1],
                          style: Vv2.t(12, 16, 600, color: fg)),
                      Text('${d.day}', style: Vv2.t(20, 26, 700, color: fg)),
                      Text(_mo[d.month - 1], style: Vv2.t(12, 16, 400, color: fg)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked != null && mounted) setState(() => s.date = picked);
  }

  // Escolha de horário: botões de meia em meia hora (07:00, 07:30, 08:00...).
  Future<void> _pickTime(_Slot s) async {
    final times = [
      for (var h = 6; h <= 21; h++) ...[
        TimeOfDay(hour: h, minute: 0),
        if (h < 21) TimeOfDay(hour: h, minute: 30),
      ]
    ];
    final picked = await showVvSheet<TimeOfDay>(
      context,
      (ctx) => VvSheet(
        title: 'Escolha o horário',
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in times)
                _ChoiceChip(
                  selected: s.time == t,
                  onTap: () => Navigator.of(ctx).pop(t),
                  width: _chipWidth(ctx, 72),
                  builder: (fg) =>
                      Text(_fmtTime(t), style: Vv2.t(15, 20, 700, color: fg)),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked != null && mounted) setState(() => s.time = picked);
  }

  Future<void> _send() async {
    final err = _validate();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final ctrl = Get.find<HomeController>();
    final msg = await ctrl.proposeNewTimes(widget.appt['id']!, [
      for (final s in _slots) {'date': _fmtDate(s.date!), 'time': _fmtTime(s.time!)}
    ]);
    if (!mounted) return;
    if (msg == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _sending = false;
        _error = msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return VvSheet(
      title: 'Sugerir outros horários',
      subtitle:
          'O tutor pediu ${widget.appt['date']} às ${widget.appt['time']}. '
          'Escolha até 3 opções com pelo menos 3 horas de antecedência. '
          'O tutor escolhe uma e a consulta fica confirmada. Se nenhuma servir, o valor é devolvido.',
      actions: [
        VvPillButton(
          label: _sending ? 'Enviando...' : 'Enviar sugestões',
          loading: _sending,
          onTap: _sending ? null : _send,
        ),
      ],
      children: [
        for (var i = 0; i < _slots.length; i++)
          Row(
            children: [
              Expanded(
                flex: 3,
                child: VvInfoCard(
                  label: _slots[i].date == null
                      ? 'Data ${i + 1}'
                      : _fmtDate(_slots[i].date!),
                  leading: const VvIcon(VvFn.calendar, size: 20, color: Vv2.primary),
                  onTap: () => _pickDate(_slots[i]),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: VvInfoCard(
                  label: _slots[i].time == null ? 'Hora' : _fmtTime(_slots[i].time!),
                  onTap: () => _pickTime(_slots[i]),
                ),
              ),
              if (_slots.length > 1)
                IconButton(
                  tooltip: 'Remover horário',
                  onPressed: () => setState(() => _slots.removeAt(i)),
                  icon: const VvIcon(VvFn.close, size: 20, color: Vv2.textSecondary),
                ),
            ],
          ),
        if (_slots.length < 3)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _slots.add(_Slot())),
              style: TextButton.styleFrom(
                  minimumSize: const Size(0, Vv2.tapMin),
                  foregroundColor: Vv2.primary),
              icon: const VvIcon(VvFn.add, size: 20, color: Vv2.primary),
              label: Text('Adicionar outro horário',
                  style: Vv2.t(14, 20, 600, color: Vv2.primary)),
            ),
          ),
        if (_error != null)
          Text(_error!, style: Vv2.t(13, 18, 600, color: const Color(0xFF9B2424))),
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final double width;
  final Widget Function(Color fg) builder;
  const _ChoiceChip({
    required this.selected,
    required this.onTap,
    required this.width,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(Vv2.rControl);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Container(
          width: width,
          constraints: const BoxConstraints(minHeight: Vv2.tapMin),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Vv2.primary : Vv2.surface,
            borderRadius: r,
            border: Border.all(color: selected ? Vv2.primary : Vv2.divider, width: 1.5),
          ),
          child: builder(selected ? Vv2.onPrimary : Vv2.text),
        ),
      ),
    );
  }
}
