part of 'home_view.dart';

class _FinanceiroTab extends GetView<HomeController> {
  const _FinanceiroTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Financeiro',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins')),
        centerTitle: false,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cards de resumo
            Row(
              children: [
                Expanded(
                    child: Obx(() => _FinCard(
                          label: 'Últimos 7 dias',
                          value:
                              'R\$ ${controller.weekEarnings.value.toStringAsFixed(2).replaceAll('.', ',')}',
                          sub: '${controller.weekCount.value} atendimento${controller.weekCount.value == 1 ? '' : 's'}',
                          color: const Color(0xFF22C55E),
                          icon: Icons.trending_up_rounded,
                          onTap: () => _showWeekDetail(context),
                        ))),
                const SizedBox(width: 12),
                Expanded(
                    child: Obx(() => _FinCard(
                          label: 'Este mês',
                          value:
                              'R\$ ${controller.monthEarnings.value.toStringAsFixed(2).replaceAll('.', ',')}',
                          sub: '${controller.monthCount.value} atendimento${controller.monthCount.value == 1 ? '' : 's'}',
                          color: AppColors.primary,
                          icon: Icons.calendar_month_rounded,
                          onTap: () => _showMonthDetail(context),
                        ))),
              ],
            ),
            const SizedBox(height: 14),
            Obx(() => _FinCard(
              label: 'A receber',
              value: 'R\$ ${controller.pendingEarnings.value.toStringAsFixed(2).replaceAll('.', ',')}',
              sub: '${controller.pendingCount.value} pagamento${controller.pendingCount.value == 1 ? '' : 's'} pendente${controller.pendingCount.value == 1 ? '' : 's'}',
              color: const Color(0xFFF59E0B),
              icon: Icons.pending_actions_rounded,
              full: true,
              onTap: () => _showPendingDetail(context),
            )),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Valores líquidos — a taxa do app já está descontada',
                style: TextStyle(fontSize: 11, color: AppColors.textLight),
              ),
            ),

            const SizedBox(height: 14),
            Obx(() => _FeeTierCard(
                  currentFee: controller.currentFeePercent,
                  paidThisMonth: controller.paidThisMonth.value,
                  nextTarget: controller.nextTierTarget,
                  nextFee: controller.nextTierPercent,
                  tiersLabel: controller.tiersLabel,
                  overrideActive: controller.hasActiveOverride,
                  overrideUntil: controller.feeOverrideUntil.value,
                )),

            const SizedBox(height: 24),
            const Text('Últimas transações',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark)),
            const SizedBox(height: 12),

            Obx(() {
              if (controller.isLoadingData.value) {
                return Column(
                  children: List.generate(4, (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: TransactionCardSkeleton(),
                  )),
                );
              }
              final txs = controller.recentTransactions;
              if (txs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text('Nenhuma transação ainda',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textMedium)),
                  ),
                );
              }
              return Column(
                children: txs.map((tx) {
                  final net = tx['net'] as double? ?? 0;
                  return _TransactionItem(
                    name: tx['name'] ?? '',
                    date: '${tx['date']}${tx['time'] != '' ? ', ${tx['time']}' : ''}',
                    value: net.toStringAsFixed(2).replaceAll('.', ','),
                    status: tx['txStatus'] == 'recebido' ? 'received' : 'pending',
                  );
                }).toList(),
              );
            }),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Chaves PIX',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark)),
                TextButton.icon(
                  onPressed: () => _showPixSheet(context),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Adicionar'),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(() {
              if (controller.pixKeys.isEmpty) {
                return _PixEmptyCard(
                    onTap: () => _showPixSheet(context));
              }
              return Column(
                children: controller.pixKeys
                    .asMap()
                    .entries
                    .map((e) => _PixKeyItem(
                          index: e.key,
                          data: e.value,
                          onRemove: () async {
                            if (!await ReauthService.confirm()) return;
                            await controller.removePixKey(e.key);
                            _pixSecurityNotice(controller);
                          },
                        ))
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _fmtMoney(double v) {
    final s = v.toStringAsFixed(2).replaceAll('.', ',');
    // add thousands separator
    final parts = s.split(',');
    final intPart = parts[0];
    final dec = parts[1];
    final buf = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buf.write('.');
      buf.write(intPart[i]);
    }
    return 'R\$ ${buf.toString()},$dec';
  }

  List<_FinDetailItem> _txToItems(List<Map<String, dynamic>> txs) {
    return txs.map((tx) {
      final gross = tx['gross'] as double? ?? 0;
      final net = tx['net'] as double? ?? 0;
      final feePct = tx['feePct'] as int? ?? 0;
      return _FinDetailItem(
        name: tx['name'] ?? '',
        date: '${tx['date']}${(tx['time'] ?? '').isNotEmpty ? ', ${tx['time']}' : ''}'
            '\n${_fmtMoney(gross)} · taxa $feePct% → você recebe',
        value: _fmtMoney(net),
        received: tx['txStatus'] == 'recebido',
      );
    }).toList();
  }

  List<_BreakdownItem> _buildBreakdown(List<Map<String, dynamic>> txs, double total) {
    final Map<String, double> groups = {};
    for (final tx in txs) {
      final name = (tx['serviceName'] as String? ?? '').toLowerCase();
      String label;
      if (name.contains('vacin')) {
        label = 'Vacinas';
      } else if (name.contains('retorno')) {
        label = 'Retornos';
      } else if (name.contains('check') || name.contains('anual')) {
        label = 'Check-ups';
      } else if (name.contains('consul')) {
        label = 'Consultas';
      } else {
        label = 'Outros';
      }
      groups[label] = (groups[label] ?? 0) + (tx['net'] as double? ?? 0);
    }
    if (total <= 0) return [];
    return groups.entries.map((e) => _BreakdownItem(
      label: e.key,
      value: _fmtMoney(e.value),
      percent: e.value / total,
    )).toList()..sort((a, b) => b.percent.compareTo(a.percent));
  }

  void _showWeekDetail(BuildContext context) {
    final txs = controller.weekTransactions;
    final total = controller.weekEarnings.value;
    final count = controller.weekCount.value;
    _showFinancialDetail(
      context: context,
      title: 'Últimos 7 dias',
      total: _fmtMoney(total),
      subtitle: '$count atendimento${count == 1 ? '' : 's'} nos últimos 7 dias',
      color: const Color(0xFF22C55E),
      icon: Icons.trending_up_rounded,
      items: _txToItems(txs),
      breakdown: _buildBreakdown(txs, total),
    );
  }

  void _showMonthDetail(BuildContext context) {
    final txs = controller.monthTransactions;
    final total = controller.monthEarnings.value;
    final count = controller.monthCount.value;
    final now = DateTime.now();
    final months = ['Jan','Fev','Mar','Abr','Mai','Jun','Jul','Ago','Set','Out','Nov','Dez'];
    _showFinancialDetail(
      context: context,
      title: 'Este mês',
      total: _fmtMoney(total),
      subtitle: '$count atendimento${count == 1 ? '' : 's'} · ${months[now.month - 1]} ${now.year}',
      color: AppColors.primary,
      icon: Icons.calendar_month_rounded,
      items: _txToItems(txs),
      breakdown: _buildBreakdown(txs, total),
    );
  }

  void _showPendingDetail(BuildContext context) {
    final txs = controller.pendingTransactions;
    final total = controller.pendingEarnings.value;
    final count = controller.pendingCount.value;
    _showFinancialDetail(
      context: context,
      title: 'A receber',
      total: _fmtMoney(total),
      subtitle: '$count pagamento${count == 1 ? '' : 's'} pendente${count == 1 ? '' : 's'}',
      color: const Color(0xFFF59E0B),
      icon: Icons.pending_actions_rounded,
      items: _txToItems(txs),
      breakdown: null,
      pendingNote: 'Agendamentos confirmados + atendimentos dos últimos 2 dias (D+2 úteis).',
    );
  }

  void _showFinancialDetail({
    required BuildContext context,
    required String title,
    required String total,
    required String subtitle,
    required Color color,
    required IconData icon,
    required List<_FinDetailItem> items,
    required List<_BreakdownItem>? breakdown,
    String? pendingNote,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, sc) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: TextStyle(
                              fontSize: 12, color: color,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins')),
                          Text(total, style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold,
                              color: color, fontFamily: 'Poppins')),
                          Text(subtitle, style: const TextStyle(
                              fontSize: 11, color: AppColors.textMedium,
                              fontFamily: 'Poppins')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: sc,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  children: [
                    // Nota de pendência
                    if (pendingNote != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFBBF24).withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 16, color: Color(0xFFD97706)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(pendingNote,
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFF92400E),
                                    fontFamily: 'Poppins'))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    // Breakdown por categoria
                    if (breakdown != null) ...[
                      const Text('Por categoria',
                          style: TextStyle(fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                              fontFamily: 'Poppins')),
                      const SizedBox(height: 10),
                      ...breakdown.map((b) => _BreakdownRow(item: b, color: color)),
                      const SizedBox(height: 20),
                    ],
                    // Lista de transações
                    const Text('Transações',
                        style: TextStyle(fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                            fontFamily: 'Poppins')),
                    const SizedBox(height: 10),
                    ...items.map((item) => _FinDetailRow(item: item)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _pixSecurityNotice(HomeController controller) {
    controller.snack(
      title: 'Chave PIX alterada',
      message:
          'Por segurança, o próximo repasse pode levar até 48h a mais.',
      icon: Icons.info_outline_rounded,
      color: const Color(0xFFF59E0B),
    );
  }

  void _showPixSheet(BuildContext context) {
    final keyCtrl = TextEditingController();
    String selectedType = 'CPF';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(24),
          child: StatefulBuilder(
            builder: (_, ss) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Adicionar chave PIX',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark)),
                const SizedBox(height: 6),
                const Text(
                  'Os pagamentos serão transferidos para essa chave.',
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textMedium),
                ),
                const SizedBox(height: 20),
                const Text('Tipo de chave',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMedium)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['CPF', 'E-mail', 'Telefone', 'Aleatória']
                      .map((t) {
                    final sel = selectedType == t;
                    return GestureDetector(
                      onTap: () => ss(() => selectedType = t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: sel
                                  ? AppColors.primary
                                  : const Color(0xFFE5E7EB)),
                        ),
                        child: Text(t,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: sel
                                    ? Colors.white
                                    : AppColors.textDark)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: keyCtrl,
                  decoration: InputDecoration(
                    hintText: selectedType == 'CPF'
                        ? '000.000.000-00'
                        : selectedType == 'E-mail'
                            ? 'seu@email.com'
                            : selectedType == 'Telefone'
                                ? '(21) 9 9999-9999'
                                : 'Cole sua chave aleatória',
                    prefixIcon: const Icon(Icons.pix_rounded,
                        color: AppColors.textLight, size: 20),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final key = keyCtrl.text.trim();
                    if (key.isEmpty) return;
                    if (!await ReauthService.confirm()) return;
                    Get.back();
                    await controller.addPixKey(selectedType, key);
                    controller.snack(
                      title: 'PIX cadastrado',
                      message:
                          'Chave $selectedType salva. Por segurança, o próximo repasse pode levar até 48h a mais.',
                      icon: Icons.check_circle_rounded,
                      color: const Color(0xFF22C55E),
                    );
                  },
                  child: const Text('Salvar chave PIX'),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Card da taxa regressiva por volume ───────────────────────────────────────

class _FeeTierCard extends StatelessWidget {
  final int currentFee;
  final int paidThisMonth;
  final int? nextTarget; // null = já garantiu a taxa mínima
  final int nextFee;
  final String tiersLabel;
  final bool overrideActive;
  final DateTime? overrideUntil;

  const _FeeTierCard({
    required this.currentFee,
    required this.paidThisMonth,
    required this.nextTarget,
    required this.nextFee,
    required this.tiersLabel,
    this.overrideActive = false,
    this.overrideUntil,
  });

  @override
  Widget build(BuildContext context) {
    // Taxa personalizada definida pela plataforma: sem barra de progresso
    if (overrideActive) {
      final untilStr = overrideUntil != null
          ? ' até ${overrideUntil!.day.toString().padLeft(2, '0')}/${overrideUntil!.month.toString().padLeft(2, '0')}/${overrideUntil!.year}'
          : '';
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.star_rounded,
                  color: AppColors.accent, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      currentFee == 0
                          ? '🎁 Você está isento de taxa$untilStr!'
                          : 'Sua taxa personalizada: $currentFee%$untilStr',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const Text('Condição especial definida pela plataforma',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.textMedium)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final atMinimum = nextTarget == null;
    final remaining = atMinimum ? 0 : nextTarget! - paidThisMonth;
    final progress = atMinimum
        ? 1.0
        : (paidThisMonth / nextTarget!).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.trending_down_rounded,
                    color: AppColors.success, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sua taxa este mês: $currentFee%',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark)),
                    const Text('Quanto mais consultas, menor a taxa',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMedium)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.success),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            atMinimum
                ? '🎉 $paidThisMonth consultas este mês — você garantiu a '
                    'taxa mínima de $nextFee% no mês que vem!'
                : '$paidThisMonth de $nextTarget consultas este mês — '
                    'faltam $remaining para garantir $nextFee% no mês que vem',
            style: const TextStyle(
                fontSize: 12, color: AppColors.textMedium, height: 1.4),
          ),
          const SizedBox(height: 6),
          Text(
            'Faixas (consultas/mês): $tiersLabel',
            style: const TextStyle(fontSize: 10, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}

class _FinCard extends StatelessWidget {
  final String label, value, sub;
  final Color color;
  final IconData icon;
  final bool full;
  final VoidCallback? onTap;
  const _FinCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.icon,
    this.full = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: full ? double.infinity : null,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(label,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textMedium)),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(value,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: color)),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(sub,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textLight)),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right_rounded,
                  color: color.withValues(alpha: 0.5), size: 20),
          ],
        ),
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final String name, date, value, status;
  const _TransactionItem(
      {required this.name,
      required this.date,
      required this.value,
      required this.status});

  @override
  Widget build(BuildContext context) {
    final received = status == 'received';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: received
                  ? const Color(0xFF22C55E).withValues(alpha: 0.1)
                  : const Color(0xFFF59E0B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              received
                  ? Icons.check_circle_outline
                  : Icons.schedule_rounded,
              color: received
                  ? const Color(0xFF22C55E)
                  : const Color(0xFFF59E0B),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark)),
                Text(date,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMedium)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: received
                          ? const Color(0xFF22C55E)
                          : AppColors.textDark)),
              Text(received ? 'Recebido' : 'A receber',
                  style: TextStyle(
                      fontSize: 10,
                      color: received
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFF59E0B))),
            ],
          ),
        ],
      ),
    );
  }
}

class _PixEmptyCard extends StatelessWidget {
  final VoidCallback onTap;
  const _PixEmptyCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: const Color(0xFF32BCAD).withValues(alpha: 0.4),
              style: BorderStyle.solid),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF32BCAD).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.pix_rounded,
                  color: Color(0xFF32BCAD), size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nenhuma chave PIX cadastrada',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  Text('Toque para adicionar uma chave',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textMedium)),
                ],
              ),
            ),
            const Icon(Icons.add_circle_outline,
                size: 20, color: Color(0xFF32BCAD)),
          ],
        ),
      ),
    );
  }
}

class _PixKeyItem extends StatelessWidget {
  final int index;
  final Map<String, String> data;
  final VoidCallback onRemove;
  const _PixKeyItem(
      {required this.index,
      required this.data,
      required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF32BCAD).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.pix_rounded,
                color: Color(0xFF32BCAD), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['type'] ?? '',
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMedium,
                        fontWeight: FontWeight.w600)),
                Text(data['key'] ?? '',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppColors.error, size: 20),
            onPressed: () => Get.defaultDialog(
              title: 'Remover chave?',
              middleText:
                  'Deseja remover a chave ${data['type']}?',
              textConfirm: 'Remover',
              textCancel: 'Cancelar',
              confirmTextColor: Colors.white,
              buttonColor: AppColors.error,
              onConfirm: () {
                Get.back();
                onRemove();
              },
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

// ─── Aba Perfil ───────────────────────────────────────────────────────────────

class _FinDetailItem {
  final String name, date, value;
  final bool received;
  const _FinDetailItem({
    required this.name, required this.date,
    required this.value, required this.received,
  });
}

class _BreakdownItem {
  final String label, value;
  final double percent;
  const _BreakdownItem({required this.label, required this.value, required this.percent});
}

class _BreakdownRow extends StatelessWidget {
  final _BreakdownItem item;
  final Color color;
  const _BreakdownRow({required this.item, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item.label, style: const TextStyle(
                  fontSize: 12, color: AppColors.textMedium, fontFamily: 'Poppins')),
              Text(item.value, style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: AppColors.textDark, fontFamily: 'Poppins')),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: item.percent,
              minHeight: 6,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinDetailRow extends StatelessWidget {
  final _FinDetailItem item;
  const _FinDetailRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: item.received
                  ? const Color(0xFF22C55E).withValues(alpha: 0.1)
                  : const Color(0xFFF59E0B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              item.received ? Icons.check_circle_outline : Icons.schedule_rounded,
              color: item.received ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: AppColors.textDark, fontFamily: 'Poppins')),
                Text(item.date, style: const TextStyle(
                    fontSize: 11, color: AppColors.textMedium, fontFamily: 'Poppins')),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(item.value, style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold,
                  color: item.received ? const Color(0xFF22C55E) : AppColors.textDark,
                  fontFamily: 'Poppins')),
              Text(item.received ? 'Recebido' : 'A receber',
                  style: TextStyle(
                      fontSize: 10, fontFamily: 'Poppins',
                      color: item.received
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFF59E0B))),
            ],
          ),
        ],
      ),
    );
  }
}
