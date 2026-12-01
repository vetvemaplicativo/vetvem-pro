import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/app_theme.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../theme/vv2/vv_icons.dart';
import '../../widgets/vv_buttons.dart';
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

/// Abre a tela de sugestão de até 3 horários. Retorna true se enviou.
Future<bool> showSuggestTimes(BuildContext context, Map<String, String> appt) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SuggestTimesSheet(appt: appt),
  );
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

  // Escolha de data: botões dos próximos 14 dias (mais fácil que o calendário);
  // "Outra data" abre o calendário para datas mais distantes.
  Future<void> _pickDate(_Slot s) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = [for (var i = 0; i < 14; i++) today.add(Duration(days: i))];
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PickerSheet(
        title: 'Escolha o dia',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in days)
                  _ChoiceChip(
                    selected: s.date != null &&
                        s.date!.year == d.year &&
                        s.date!.month == d.month &&
                        s.date!.day == d.day,
                    onTap: () => Navigator.of(ctx).pop(d),
                    width: 76,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(d == today ? 'Hoje' : _wd[d.weekday - 1],
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        Text('${d.day}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(_mo[d.month - 1], style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: s.date ?? today.add(const Duration(days: 1)),
                  firstDate: today,
                  lastDate: today.add(const Duration(days: 60)),
                );
                if (d != null && ctx.mounted) Navigator.of(ctx).pop(d);
              },
              icon: const Icon(Icons.calendar_month_outlined, size: 18),
              label: const Text('Outra data'),
            ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => s.date = picked);
  }

  // Escolha de horário: botões de meia em meia hora (07:00, 07:30, 08:00...).
  Future<void> _pickTime(_Slot s) async {
    final times = [
      for (var h = 6; h <= 21; h++) ...[
        TimeOfDay(hour: h, minute: 0),
        if (h < 21) TimeOfDay(hour: h, minute: 30),
      ]
    ];
    final picked = await showModalBottomSheet<TimeOfDay>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PickerSheet(
        title: 'Escolha o horário',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in times)
              _ChoiceChip(
                selected: s.time != null &&
                    s.time!.hour == t.hour &&
                    s.time!.minute == t.minute,
                onTap: () => Navigator.of(ctx).pop(t),
                width: 72,
                child: Text(_fmtTime(t),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => s.time = picked);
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.fromLTRB(
            24, 20, 24, 20 + MediaQuery.of(context).padding.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sugerir outros horários',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'O tutor pediu ${widget.appt['date']} às ${widget.appt['time']}. '
                'Escolha até 3 opções com pelo menos 3 horas de antecedência. '
                'O tutor escolhe uma e a consulta fica confirmada. Se nenhuma servir, o valor é devolvido.',
                style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.textMedium),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < _slots.length; i++) ...[
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(_slots[i]),
                        icon: const Icon(Icons.calendar_today_outlined, size: 18),
                        label: Text(_slots[i].date == null
                            ? 'Data ${i + 1}'
                            : _fmtDate(_slots[i].date!)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickTime(_slots[i]),
                        icon: const Icon(Icons.access_time_rounded, size: 18),
                        label: Text(_slots[i].time == null
                            ? 'Hora'
                            : _fmtTime(_slots[i].time!)),
                      ),
                    ),
                    if (_slots.length > 1)
                      IconButton(
                        onPressed: () => setState(() => _slots.removeAt(i)),
                        icon: const Icon(Icons.close_rounded, color: AppColors.textMedium),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (_slots.length < 3)
                TextButton.icon(
                  onPressed: () => setState(() => _slots.add(_Slot())),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Adicionar outro horário'),
                ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _sending ? null : _send,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Vv2.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(_sending ? 'Enviando...' : 'Enviar sugestões',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Folha que sobe de baixo para escolher dia ou horário.
class _PickerSheet extends StatelessWidget {
  final String title;
  final Widget child;
  const _PickerSheet({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + MediaQuery.of(context).padding.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final double width;
  final Widget child;
  const _ChoiceChip({
    required this.selected,
    required this.onTap,
    required this.width,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Vv2.primaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? Vv2.primary : const Color(0xFFE5E7EB), width: 1.5),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: selected ? Colors.white : AppColors.textDark),
          child: child,
        ),
      ),
    );
  }
}
