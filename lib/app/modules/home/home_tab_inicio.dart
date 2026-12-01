part of 'home_view.dart';

class _InicioTab extends GetView<HomeController> {
  const _InicioTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            // Não fixar: ao encolher até a altura da barra o conteúdo do
            // cabeçalho (foto, nome, selo) ficava cortado ao meio.
            pinned: false,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.primary,
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Obx(() {
                          final photoUrl = controller.professionalPhotoUrl.value;
                          if (photoUrl.isNotEmpty) {
                            return CircleAvatar(
                              radius: 30,
                              backgroundImage: photoUrl.startsWith('data:image')
                                  ? MemoryImage(base64Decode(photoUrl.split(',').last))
                                  : NetworkImage(photoUrl) as ImageProvider,
                            );
                          }
                          return Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_rounded,
                                color: Colors.white, size: 32),
                          );
                        }),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Bom dia,',
                                  style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 15,
                                      fontFamily: 'Poppins')),
                              Obx(() => Text(
                                  controller.professionalName.value.isNotEmpty
                                      ? controller.professionalName.value.split(' ').first
                                      : (FirebaseAuth.instance.currentUser?.displayName?.split(' ').first ?? 'Profissional'),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins'))),
                              const SizedBox(height: 6),
                              Obx(() => _AccountStatusBadge(
                                  status: controller.accountStatus.value)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined,
                              color: Colors.white),
                          onPressed: () =>
                              _showNotifications(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() {
                    final c = Get.find<HomeController>();
                    final available = c.isAvailable.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: available
                              ? const Color(0xFF22C55E).withValues(alpha: 0.3)
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            available ? Icons.check_circle_rounded : Icons.pause_circle_rounded,
                            color: available ? const Color(0xFF22C55E) : AppColors.textMedium,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  available ? 'Recebendo novos pedidos' : 'Pausado — não recebe pedidos',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: available ? AppColors.textDark : AppColors.textMedium,
                                      fontFamily: 'Poppins'),
                                ),
                                if (!available)
                                  const Text(
                                    'Você não aparece para novos agendamentos',
                                    style: TextStyle(fontSize: 11, color: AppColors.textLight, fontFamily: 'Poppins'),
                                  ),
                              ],
                            ),
                          ),
                          Switch(
                            value: available,
                            activeThumbColor: const Color(0xFF22C55E),
                            onChanged: (_) => c.toggleAvailability(),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                          child: Obx(() => _SummaryCard(
                                icon: Icons.attach_money_rounded,
                                color: const Color(0xFF22C55E),
                                label: 'Últimos 7 dias',
                                value:
                                    'R\$ ${controller.weekEarnings.value.toStringAsFixed(0)}',
                              ))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Obx(() => _SummaryCard(
                                icon: Icons.star_rounded,
                                color: const Color(0xFFF59E0B),
                                label: 'Avaliação',
                                value:
                                    '${controller.rating.value.toStringAsFixed(1)} (${controller.totalReviews.value})',
                              ))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const CalcEntryCard(),
                  // Banner de status da conta
                  Obx(() {
                    final status = controller.accountStatus.value;
                    // 'approved' é o valor real gravado pelo painel admin;
                    // 'active' é só legado de contas anteriores a esse fluxo.
                    if (status == 'approved' || status == 'active') {
                      return const SizedBox();
                    }
                    return _StatusBanner(
                      status: status,
                      missingDocs: controller.docsLoaded.value && controller.missingDocs,
                      docs: Map<String, String>.from(controller.docStatuses),
                      rejectionReason: controller.rejectionReason.value,
                      onSendDocs: controller.openDocuments,
                    );
                  }),
                  const SizedBox(height: 24),
                  const Text('Próximos atendimentos',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark)),
                  const SizedBox(height: 12),
                  Obx(() {
                    if (controller.isLoadingData.value) {
                      return Column(
                        children: List.generate(3, (_) => const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: AppointmentCardSkeleton(),
                        )),
                      );
                    }
                    if (controller.upcomingAppointments.isEmpty) {
                      return const _EmptyDay();
                    }
                    return Column(
                      children: controller.upcomingAppointments
                          .asMap()
                          .entries
                          .map((e) => _AppointmentCard(
                              index: e.key, appt: e.value))
                          .toList(),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      builder: (_) => const _NotificationsSheet(),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, value;
  const _SummaryCard(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMedium)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark)),
        ],
      ),
    );
  }
}

String _shortDate(String date) {
  // "25/06/2026" → "25/06"
  final parts = date.split('/');
  if (parts.length >= 2) return '${parts[0]}/${parts[1]}';
  return date;
}

class _AppointmentCard extends GetView<HomeController> {
  final int index;
  final Map<String, String> appt;
  const _AppointmentCard({required this.index, required this.appt});

  @override
  Widget build(BuildContext context) {
    final isPending = appt['status'] == 'pending' || appt['status'] == 'pending_confirmation';
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.appointmentDetail, arguments: appt),
      child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPending
              ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
      Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if ((appt['date'] ?? '').isNotEmpty)
                  Text(
                    _shortDate(appt['date']!),
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        fontFamily: 'Poppins'),
                  ),
                Text(appt['time']!,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontFamily: 'Poppins')),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      appt['petSpecies'] == 'cat' ? '🐱' : appt['petSpecies'] == 'dog' ? '🐶' : '🐾',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 4),
                    Text(appt['pet']!,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.textDark)),
                    const SizedBox(width: 6),
                    if (isPending)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('Pendente',
                            style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFFD97706),
                                fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                Text(appt['owner']!,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMedium)),
                Text(appt['service']!,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (!isPending)
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textLight, size: 20),
        ],
      ),
      if (isPending) ...[
        const SizedBox(height: 14),
        PendingActions(
          appt: appt,
          onAccept: () => controller.confirmAppointment(appt['id']!),
          onReject: () => _confirmReject(context, appt['id']!, appt['canRelocate'] == '1'),
          onSuggest: () => showSuggestTimes(context, appt),
        ),
      ],
        ],
      ),
      ),
    );
  }

  void _confirmReject(BuildContext context, String id, bool relocatable) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Recusar consulta?',
            style: TextStyle(fontFamily: 'Poppins')),
        content: Text(relocatable
            ? 'Sua consulta será oferecida a outros profissionais que possam atender o tutor no mesmo dia e horário. Se nenhum puder, o valor é devolvido ao tutor.'
            : 'Se já houver pagamento, o valor será estornado ao cliente.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar',
                  style: TextStyle(color: AppColors.textMedium))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              controller.rejectAppointment(id);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            child: const Text('Recusar'),
          ),
        ],
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 40, color: AppColors.textLight),
            SizedBox(height: 10),
            Text('Nenhum próximo atendimento',
                style: TextStyle(
                    color: AppColors.textMedium, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

// ─── Widgets de status da conta ──────────────────────────────────────────────

class _AccountStatusBadge extends StatelessWidget {
  final String status;
  const _AccountStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    // 'approved' é o valor real gravado pelo painel admin/fluxo de aprovação;
    // 'active' é só o legado de contas anteriores a esse fluxo existir.
    final isActive = status == 'approved' || status == 'active';
    final label = isActive
        ? 'Conta ativa'
        : status == 'suspended'
            ? 'Conta suspensa'
            : 'Em análise';
    final dotColor = isActive
        ? const Color(0xFF4ADE80)
        : status == 'suspended'
            ? const Color(0xFFF87171)
            : const Color(0xFFFBBF24);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7, height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: dotColor == const Color(0xFF4ADE80)
                      ? const Color(0xFF16A34A)
                      : dotColor == const Color(0xFFF87171)
                          ? const Color(0xFFDC2626)
                          : const Color(0xFFD97706),
                  fontFamily: 'Poppins')),
        ],
      ),
    );
  }
}

class _ProfileStatusBadge extends StatelessWidget {
  final String status;
  const _ProfileStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    // 'approved' é o valor real gravado pelo painel admin/fluxo de aprovação;
    // 'active' é só o legado de contas anteriores a esse fluxo existir.
    final isActive = status == 'approved' || status == 'active';
    final label = isActive
        ? 'Conta ativa'
        : status == 'suspended'
            ? 'Conta suspensa'
            : 'Em análise';
    final bg = isActive
        ? const Color(0xFFDCFCE7)
        : status == 'suspended'
            ? const Color(0xFFFEE2E2)
            : const Color(0xFFFEF3C7);
    final fg = isActive
        ? const Color(0xFF166534)
        : status == 'suspended'
            ? const Color(0xFF991B1B)
            : const Color(0xFF92400E);
    final icon = isActive
        ? Icons.verified_rounded
        : status == 'suspended'
            ? Icons.block_rounded
            : Icons.hourglass_top_rounded;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: 14),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg)),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final String status;
  final bool missingDocs;
  final Map<String, String> docs;
  final String rejectionReason;
  final VoidCallback onSendDocs;
  const _StatusBanner({
    required this.status,
    required this.missingDocs,
    this.docs = const {},
    this.rejectionReason = '',
    required this.onSendDocs,
  });

  static const _docLabels = {'rg': 'RG / CNH', 'crmv': 'CRMV'};

  // (texto, cor, ícone) do estado de cada documento
  (String, Color, IconData) _docState(String type) {
    switch (docs[type]) {
      case 'approved':
        return ('Aprovado', const Color(0xFF16A34A), Icons.check_circle_rounded);
      case 'rejected':
        return ('Recusado', const Color(0xFFDC2626), Icons.cancel_rounded);
      case 'submitted':
        return ('Em análise', const Color(0xFFD97706), Icons.hourglass_top_rounded);
      default:
        return ('Não enviado', const Color(0xFFDC2626), Icons.upload_file_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRejected = status == 'rejected';
    final isSuspended = status == 'suspended';
    final hasRejectedDoc = docs.values.any((s) => s == 'rejected');
    final needsAction = isRejected || (missingDocs && !isSuspended);

    final Color accent = (isRejected || isSuspended || hasRejectedDoc)
        ? const Color(0xFFDC2626)
        : needsAction
            ? const Color(0xFFEA580C)
            : const Color(0xFFD97706);
    final Color bg = (isRejected || isSuspended || hasRejectedDoc)
        ? const Color(0xFFFEF2F2)
        : const Color(0xFFFFF7ED);

    final String title = isRejected
        ? 'Cadastro não aprovado'
        : isSuspended
            ? 'Conta suspensa'
            : hasRejectedDoc
                ? 'Documento recusado'
                : missingDocs
                    ? 'Faltam seus documentos'
                    : 'Conta em análise';
    final String text = isRejected
        ? (rejectionReason.isNotEmpty
            ? 'Motivo: $rejectionReason Corrija e reenvie seus documentos para uma nova análise.'
            : 'Confira seus documentos e reenvie para uma nova análise.')
        : isSuspended
            ? 'Entre em contato com o suporte para reativar.'
            : hasRejectedDoc
                ? 'Um dos documentos não foi aceito. Reenvie uma foto nítida e legível para liberarmos sua conta.'
                : missingDocs
                    ? 'Sem eles não conseguimos liberar sua conta para receber atendimentos. Envie agora o RG/CNH e o CRMV.'
                    : 'Estamos verificando seus documentos. Em até 24h sua conta será ativada.';
    final String buttonLabel = isRejected
        ? 'Corrigir e reenviar'
        : hasRejectedDoc
            ? 'Reenviar documento'
            : 'Enviar documentos';
    final IconData icon = (isRejected || isSuspended)
        ? Icons.block_rounded
        : needsAction
            ? Icons.error_outline_rounded
            : Icons.hourglass_top_rounded;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: needsAction ? 0.55 : 0.35), width: needsAction ? 1.5 : 1),
        boxShadow: needsAction
            ? [BoxShadow(color: accent.withValues(alpha: 0.12), blurRadius: 14, offset: const Offset(0, 5))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: accent)),
                    const SizedBox(height: 3),
                    Text(text,
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: Color(0xFF4B5563))),
                  ],
                ),
              ),
            ],
          ),
          if (needsAction && !isSuspended) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in _docLabels.keys)
                  Builder(builder: (_) {
                    final (label, color, ic) = _docState(t);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: color.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(ic, size: 14, color: color),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text('${_docLabels[t]}: $label',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: color)),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onSendDocs,
                icon: const Icon(Icons.upload_file_rounded, size: 20),
                label: Text(buttonLabel,
                    style: const TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Aba Agenda ───────────────────────────────────────────────────────────────
