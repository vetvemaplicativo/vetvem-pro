part of 'home_view.dart';

class _AgendaTab extends StatefulWidget {
  const _AgendaTab();

  @override
  State<_AgendaTab> createState() => _AgendaTabState();
}

class _AgendaTabState extends State<_AgendaTab> {
  late DateTime _focusedMonth;
  DateTime? _selectedDay;
  int _segment = 0; // 0 = Agenda, 1 = Histórico

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  String _monthLabel(DateTime d) {
    const months = [
      '', 'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
      'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ];
    return '${months[d.month]} ${d.year}';
  }

  List<DateTime?> _buildCalendarDays() {
    final first = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final startOffset = first.weekday % 7;
    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final cells = <DateTime?>[];
    for (int i = 0; i < startOffset; i++) {
      cells.add(null);
    }
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_focusedMonth.year, _focusedMonth.month, d));
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: Vv2.canvas,
      body: Column(
        children: [
          Container(
            color: Vv2.brand,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(Vv2.gutter, 16, Vv2.gutter, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text('Agenda',
                          style: Vv2.t(24, 32, 700, color: Vv2.onBrand)),
                    ),
                    const SizedBox(height: 12),
                    _segmented(),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _segment == 0
                ? _buildAgendaContent(ctrl)
                : _HistoricoContent(ctrl: ctrl),
          ),
        ],
      ),
    );
  }

  Widget _segmented() {
    Widget item(String label, int i) {
      final sel = _segment == i;
      return Expanded(
        child: Semantics(
          button: true,
          selected: sel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _segment = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: sel ? Vv2.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(Vv2.rPill),
              ),
              child: Text(label,
                  style: Vv2.t(14, 20, 600,
                      color: sel ? Vv2.primary : Vv2.onBrand)),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(Vv2.rPill),
      ),
      child: Row(children: [item('Agenda', 0), item('Histórico', 1)]),
    );
  }

  // ── Conteúdo da aba Agenda (calendário + lista do dia) ─────────────

  Widget _buildAgendaContent(HomeController ctrl) {
    final cells = _buildCalendarDays();
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(Vv2.gutter),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          decoration: BoxDecoration(
            color: Vv2.surface,
            borderRadius: BorderRadius.circular(Vv2.rCard),
            boxShadow: Vv2.cardShadow,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Mês anterior',
                    constraints: const BoxConstraints(
                        minWidth: Vv2.tapMin, minHeight: Vv2.tapMin),
                    icon: const VvIcon(VvFn.back, size: 20, color: Vv2.text),
                    onPressed: () => setState(() {
                      _focusedMonth = DateTime(
                          _focusedMonth.year, _focusedMonth.month - 1);
                    }),
                  ),
                  Text(_monthLabel(_focusedMonth), style: Vv2.t(16, 24, 700)),
                  IconButton(
                    tooltip: 'Próximo mês',
                    constraints: const BoxConstraints(
                        minWidth: Vv2.tapMin, minHeight: Vv2.tapMin),
                    icon: const VvIcon(VvFn.forward, size: 20, color: Vv2.text),
                    onPressed: () => setState(() {
                      _focusedMonth = DateTime(
                          _focusedMonth.year, _focusedMonth.month + 1);
                    }),
                  ),
                ],
              ),
              Row(
                children: ['D', 'S', 'T', 'Q', 'Q', 'S', 'S']
                    .map((d) => Expanded(
                          child: Center(
                            child: Text(d,
                                style: Vv2.t(12, 16, 600,
                                    color: Vv2.textSecondary)),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 6),
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 1,
                ),
                itemCount: cells.length,
                itemBuilder: (_, i) {
                  final day = cells[i];
                  if (day == null) return const SizedBox();
                  final isSelected = _selectedDay != null &&
                      DateUtils.isSameDay(day, _selectedDay);
                  final isToday = DateUtils.isSameDay(day, now);
                  final dateStr = _formatDate(day);
                  final hasAppt =
                      ctrl.allAppointments.any((a) => a['date'] == dateStr);

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selectedDay = day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Vv2.primary
                            : isToday
                                ? Vv2.primaryContainer
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(Vv2.rControl),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '${day.day}',
                            style: Vv2.t(14, 20, isSelected || isToday ? 700 : 500,
                                color: isSelected ? Vv2.onPrimary : Vv2.text),
                          ),
                          if (hasAppt)
                            Positioned(
                              bottom: 4,
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: isSelected ? Vv2.onPrimary : Vv2.brand,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (_selectedDay == null) return const _EmptyDay();
          final dateStr = _formatDate(_selectedDay!);
          final appts =
              ctrl.allAppointments.where((a) => a['date'] == dateStr).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const VvIcon(VvFn.calendar, size: 18, color: Vv2.primary),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      appts.isEmpty
                          ? dateStr
                          : '$dateStr · ${appts.length} consulta${appts.length > 1 ? 's' : ''}',
                      style: Vv2.t(14, 20, 600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (appts.isEmpty)
                const _EmptyDay()
              else
                for (var i = 0; i < appts.length; i++) ...[
                  _AppointmentCard(index: i, appt: appts[i]),
                  const SizedBox(height: 12),
                ],
            ],
          );
        }),
      ],
    );
  }
}

// ─── Histórico de consultas (widget separado para ter estado próprio) ─────────

class _HistoricoContent extends StatefulWidget {
  final HomeController ctrl;
  const _HistoricoContent({required this.ctrl});

  @override
  State<_HistoricoContent> createState() => _HistoricoContentState();
}

class _HistoricoContentState extends State<_HistoricoContent> {
  // 0=Todos 1=Concluídas 2=Canceladas/Recusadas
  int _filter = 0;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const _statusLabels = {
    'completed': 'Concluída',
    'cancelled': 'Cancelada',
    'rejected': 'Recusada',
    'confirmed': 'Confirmada',
    'pending_confirmation': 'Aguardando',
    'pending_payment': 'Aguard. pagamento',
  };

  static VvStatusKind _kind(String s) => switch (s) {
        'completed' => VvStatusKind.success,
        'cancelled' || 'rejected' => VvStatusKind.danger,
        'confirmed' => VvStatusKind.info,
        'pending_confirmation' || 'pending_payment' => VvStatusKind.warning,
        _ => VvStatusKind.neutral,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Vv2.gutter, 12, Vv2.gutter, 8),
          child: TextField(
            controller: _searchCtrl,
            style: Vv2.t(14, 20, 400),
            onChanged: (v) =>
                setState(() => _searchQuery = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Buscar por pet ou tutor',
              hintStyle: Vv2.t(14, 20, 400, color: Vv2.outline),
              prefixIcon: const Padding(
                padding: EdgeInsets.all(14),
                child: VvIcon(VvFn.search, size: 20, color: Vv2.outline),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Limpar busca',
                      icon: const VvIcon(VvFn.close, size: 18, color: Vv2.outline),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Vv2.surface,
              constraints: const BoxConstraints(minHeight: Vv2.fieldMin),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Vv2.rControl),
                borderSide: const BorderSide(color: Vv2.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Vv2.rControl),
                borderSide: const BorderSide(color: Vv2.primary, width: 2),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Vv2.gutter, 0, Vv2.gutter, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChip(
                  label: 'Todos',
                  selected: _filter == 0,
                  onTap: () => setState(() => _filter = 0)),
              _FilterChip(
                  label: 'Concluídas',
                  selected: _filter == 1,
                  onTap: () => setState(() => _filter = 1)),
              _FilterChip(
                  label: 'Canceladas',
                  selected: _filter == 2,
                  onTap: () => setState(() => _filter = 2)),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            final all = widget.ctrl.allAppointments.where((a) {
              final s = a['status'] ?? '';
              final matchFilter = switch (_filter) {
                1 => s == 'completed',
                2 => s == 'cancelled' || s == 'rejected',
                _ => true,
              };
              if (!matchFilter) return false;
              if (_searchQuery.isEmpty) return true;
              final pet = '${a['pet'] ?? ''} ${_allPetNames(a)}'.toLowerCase();
              final owner = (a['owner'] ?? '').toLowerCase();
              return pet.contains(_searchQuery) || owner.contains(_searchQuery);
            }).toList()
              ..sort((a, b) {
                final da = a['date'] ?? '';
                final db = b['date'] ?? '';
                final ta = a['time'] ?? '';
                final tb = b['time'] ?? '';
                final cmp = db.compareTo(da);
                return cmp != 0 ? cmp : tb.compareTo(ta);
              });

            if (all.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const VvIcon(VvFn.emptySearch, size: 48, color: Vv2.outline),
                    const SizedBox(height: 12),
                    Text('Nenhuma consulta encontrada',
                        style: Vv2.t(14, 20, 400, color: Vv2.textSecondary)),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(Vv2.gutter),
              itemCount: all.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final appt = all[i];
                final status = appt['status'] ?? '';
                final statusLabel = _statusLabels[status] ?? status;
                final rating = appt['rating'];
                final stars = int.tryParse((rating ?? '').toString()) ?? 0;

                return Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        Get.toNamed(Routes.appointmentDetail, arguments: appt),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Vv2.surface,
                        borderRadius: BorderRadius.circular(Vv2.rCard),
                        boxShadow: Vv2.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                    color: Vv2.primaryContainer,
                                    shape: BoxShape.circle),
                                child: const Center(
                                    child: VvIcon(VvFn.petFallback,
                                        size: 22, color: Vv2.primary)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(appt['pet'] ?? '',
                                        style: Vv2.t(16, 24, 600)),
                                    Text(appt['owner'] ?? '',
                                        style: Vv2.bodyMedium),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              VvStatusChip(statusLabel, kind: _kind(status)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            [
                              '${appt['date'] ?? ''} · ${appt['time'] ?? ''}',
                              if ((appt['service'] ?? '').isNotEmpty)
                                appt['service']!,
                              if ((appt['value'] ?? '').isNotEmpty)
                                'R\$ ${appt['value']}',
                            ].join(' · '),
                            style: Vv2.bodyMedium,
                          ),
                          if (stars > 0) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text('Avaliação ', style: Vv2.bodySmall),
                                ...List.generate(
                                  5,
                                  (si) => Icon(
                                    si < stars
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 16,
                                    color: const Color(0xFFF5A623),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? Vv2.primary : Vv2.surface,
            borderRadius: BorderRadius.circular(Vv2.rPill),
            border: Border.all(color: selected ? Vv2.primary : Vv2.divider),
          ),
          child: Text(label,
              style: Vv2.t(14, 20, 600,
                  color: selected ? Vv2.onPrimary : Vv2.textSecondary)),
        ),
      ),
    );
  }
}

// ─── Aba Serviços ─────────────────────────────────────────────────────────────
