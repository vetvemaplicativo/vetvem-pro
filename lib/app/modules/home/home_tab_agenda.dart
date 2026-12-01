part of 'home_view.dart';

class _AgendaTab extends StatefulWidget {
  const _AgendaTab();

  @override
  State<_AgendaTab> createState() => _AgendaTabState();
}

class _AgendaTabState extends State<_AgendaTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late DateTime _focusedMonth;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final cells = <DateTime?>[];
    for (int i = 0; i < startOffset; i++) cells.add(null);
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_focusedMonth.year, _focusedMonth.month, d));
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text('Agenda',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins')),
        centerTitle: false,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              fontFamily: 'Poppins'),
          unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 14,
              fontFamily: 'Poppins'),
          tabs: const [
            Tab(text: 'Agenda'),
            Tab(text: 'Histórico'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAgendaContent(ctrl),
          _buildHistoricoContent(ctrl),
        ],
      ),
    );
  }

  // ── Conteúdo da aba Agenda (calendário + lista do dia) ─────────────

  Widget _buildAgendaContent(HomeController ctrl) {
    final cells = _buildCalendarDays();
    return Column(
      children: [
        // ── Calendário ─────────────────────────────────────────────
        Container(
          color: AppColors.primary,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            children: [
              // Navegação de mês
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: () => setState(() {
                      _focusedMonth = DateTime(
                          _focusedMonth.year, _focusedMonth.month - 1);
                    }),
                  ),
                  Text(
                    _monthLabel(_focusedMonth),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        fontFamily: 'Poppins'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed: () => setState(() {
                      _focusedMonth = DateTime(
                          _focusedMonth.year, _focusedMonth.month + 1);
                    }),
                  ),
                ],
              ),
              // Cabeçalho dias da semana
              Row(
                children: ['D', 'S', 'T', 'Q', 'Q', 'S', 'S']
                    .map((d) => Expanded(
                          child: Center(
                            child: Text(d,
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Poppins')),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 6),
              // Grid de dias
              GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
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
                      day.year == _selectedDay!.year &&
                      day.month == _selectedDay!.month &&
                      day.day == _selectedDay!.day;
                  final isToday = day.year == DateTime.now().year &&
                      day.month == DateTime.now().month &&
                      day.day == DateTime.now().day;
                  final dateStr = _formatDate(day);
                  final hasAppt = ctrl.allAppointments
                      .any((a) => a['date'] == dateStr);

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white
                            : isToday
                                ? Colors.white.withValues(alpha: 0.2)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected || isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.white,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          if (hasAppt && !isSelected)
                            Positioned(
                              bottom: 3,
                              child: Container(
                                width: 4,
                                height: 4,
                                decoration: const BoxDecoration(
                                  color: Colors.white70,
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

        // ── Lista de consultas do dia selecionado ──────────────────
        Expanded(
          child: Obx(() {
            if (_selectedDay == null) {
              return const Center(child: _EmptyDay());
            }
            final dateStr = _formatDate(_selectedDay!);
            final appts = ctrl.allAppointments
                .where((a) => a['date'] == dateStr)
                .toList();
            if (appts.isEmpty) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 16, color: AppColors.textLight),
                        const SizedBox(width: 8),
                        Text(
                          dateStr,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMedium),
                        ),
                      ],
                    ),
                  ),
                  const Expanded(child: Center(child: _EmptyDay())),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        '$dateStr · ${appts.length} consulta${appts.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: appts.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (_, i) =>
                        _AppointmentCard(index: i, appt: appts[i]),
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  // ── Conteúdo da aba Histórico ───────────────────────────────────────

  Widget _buildHistoricoContent(HomeController ctrl) {
    return _HistoricoContent(ctrl: ctrl);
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

  static const _statusColors = {
    'completed': Color(0xFF22C55E),
    'cancelled': Color(0xFFEF4444),
    'rejected': Color(0xFFEF4444),
    'confirmed': AppColors.primary,
    'pending_confirmation': Color(0xFFF59E0B),
    'pending_payment': Color(0xFFF59E0B),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Busca ────────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Buscar por pet ou tutor...',
              hintStyle: const TextStyle(
                  fontSize: 13, color: AppColors.textLight, fontFamily: 'Poppins'),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textLight),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18, color: AppColors.textLight),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF3F4F6),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        // ── Filtros ─────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(
            children: [
              _FilterChip(label: 'Todos', selected: _filter == 0,
                  onTap: () => setState(() => _filter = 0)),
              const SizedBox(width: 8),
              _FilterChip(label: 'Concluídas', selected: _filter == 1,
                  onTap: () => setState(() => _filter = 1)),
              const SizedBox(width: 8),
              _FilterChip(label: 'Canceladas', selected: _filter == 2,
                  onTap: () => setState(() => _filter = 2)),
            ],
          ),
        ),
        const Divider(height: 1),

        // ── Lista ───────────────────────────────────────────────────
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
                // Ordena por data decrescente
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
                    Icon(Icons.history_rounded,
                        size: 56, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text(
                      'Nenhuma consulta encontrada',
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                          fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: all.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final appt = all[i];
                final status = appt['status'] ?? '';
                final statusLabel = _statusLabels[status] ?? status;
                final statusColor = _statusColors[status] ?? AppColors.textLight;
                final rating = appt['rating'];

                return GestureDetector(
                  onTap: () => Get.toNamed(Routes.appointmentDetail, arguments: appt),
                  child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabeçalho: pet + status
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.pets,
                                color: AppColors.primary, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appt['pet'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: AppColors.textDark,
                                      fontFamily: 'Poppins'),
                                ),
                                Text(
                                  appt['owner'] ?? '',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMedium,
                                      fontFamily: 'Poppins'),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                  fontFamily: 'Poppins'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      // Detalhes
                      Row(
                        children: [
                          _InfoChip(
                              icon: Icons.calendar_today_outlined,
                              label: appt['date'] ?? ''),
                          const SizedBox(width: 12),
                          _InfoChip(
                              icon: Icons.access_time_outlined,
                              label: appt['time'] ?? ''),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _InfoChip(
                              icon: Icons.medical_services_outlined,
                              label: appt['service'] ?? ''),
                          const SizedBox(width: 12),
                          _InfoChip(
                              icon: Icons.attach_money,
                              label: 'R\$ ${appt['value'] ?? ''}'),
                        ],
                      ),
                      // Avaliação do cliente (se houver)
                      if (rating != null && rating != '') ...[
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Avaliação: ',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMedium,
                                    fontFamily: 'Poppins')),
                            ...List.generate(5, (si) => Icon(
                                  si < (int.tryParse(rating.toString()) ?? 0)
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 14,
                                  color: Colors.amber,
                                )),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                ); // GestureDetector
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textMedium,
              fontFamily: 'Poppins'),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textLight),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMedium,
                fontFamily: 'Poppins')),
      ],
    );
  }
}

// ─── Aba Serviços ─────────────────────────────────────────────────────────────
