part of 'home_view.dart';

class _EditField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final TextInputType keyboard;
  final int maxLines;

  const _EditField({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.keyboard = TextInputType.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Vv2.t(13, 18, 600, color: Vv2.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboard,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: Vv2.outline),
          ),
        ),
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  // Vem do TaxonomyService (config/species no Firestore).
  List<(String, String)> get _allSpecies => Get.find<TaxonomyService>()
      .species
      .map((s) => (s.key, '${s.emoji} ${s.label}'))
      .toList();

  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _bioCtrl;
  late TextEditingController _crmvCtrl;
  late List<String> _selectedSpecies;
  late List<String> _selectedCategories;
  late Set<String> _selectedDays;
  late List<String> _selectedTimes;

  @override
  void initState() {
    super.initState();
    final c = Get.find<HomeController>();
    _nameCtrl = TextEditingController(text: c.professionalName.value);
    _phoneCtrl = TextEditingController(text: c.professionalPhone.value);
    _bioCtrl = TextEditingController(text: c.professionalBio.value);
    _crmvCtrl = TextEditingController(text: c.professionalCrmv.value);
    _selectedSpecies = List<String>.from(c.animalSpecies);
    _selectedCategories = List<String>.from(c.professionalCategories);
    _selectedDays = Set<String>.from(c.professionalDays);
    _selectedTimes = List<String>.from(c.professionalTimes);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _crmvCtrl.dispose();
    super.dispose();
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 2),
        child: Text(t, style: Vv2.t(15, 20, 700)),
      );

  Widget _chips<T>(Iterable<T> values, String Function(T) label,
          bool Function(T) selected, void Function(T) toggle) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in values)
            VvSelectChip(
              label: label(v),
              selected: selected(v),
              onTap: () => setState(() => toggle(v)),
            ),
        ],
      );

  void _flip(dynamic set, String v) =>
      set.contains(v) ? set.remove(v) : set.add(v);

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HomeController>();
    return Theme(
      data: vvScreenTheme(context),
      child: VvSheet(
        title: 'Editar perfil',
        actions: [
          VvPillButton(
            label: 'Salvar alterações',
            onTap: () async {
                  Get.back();
                  final crmvChanged = await c.updateProfile(
                    name: _nameCtrl.text.trim(),
                    phone: _phoneCtrl.text.trim(),
                    bio: _bioCtrl.text.trim(),
                    crmv: _crmvCtrl.text.trim(),
                    species: _selectedSpecies,
                    categories: _selectedCategories,
                    days: _selectedDays.toList(),
                    times: _selectedTimes,
                  );
                  if (crmvChanged) {
                    c.snack(
                      title: 'CRMV em revisão',
                      message:
                          'Envie o novo documento do CRMV em Perfil → Documentos. Seu perfil fica oculto até a aprovação.',
                      icon: Icons.info_outline_rounded,
                      color: const Color(0xFFF59E0B),
                    );
                    return;
                  }
                  c.snack(
                    title: 'Perfil atualizado',
                    message: 'Suas informações foram salvas.',
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF22C55E),
                  );
                },
          ),
        ],
        children: [
          _EditField(ctrl: _nameCtrl, label: 'Nome completo', icon: Icons.person_outline),
          _EditField(ctrl: _phoneCtrl, label: 'Telefone', icon: Icons.phone_outlined, keyboard: TextInputType.phone),
          _EditField(ctrl: _crmvCtrl, label: 'CRMV / Certificação', icon: Icons.badge_outlined),
          _EditField(ctrl: _bioCtrl, label: 'Sobre mim', icon: Icons.info_outline, maxLines: 4),
          _title('Especialidades que ofereço'),
          Obx(() => _chips<String>(
                Get.find<TaxonomyService>().specialtyValues,
                (v) => v,
                (v) => _selectedCategories.contains(v),
                (v) => _flip(_selectedCategories, v),
              )),
          _title('Espécies que atendo'),
          _chips<(String, String)>(
            _allSpecies,
            (v) => v.$2,
            (v) => _selectedSpecies.contains(v.$1),
            (v) => _flip(_selectedSpecies, v.$1),
          ),
          _title('Dias disponíveis'),
          _chips<String>(
            RegisterController.allDays,
            (v) => v,
            (v) => _selectedDays.contains(v),
            (v) => _flip(_selectedDays, v),
          ),
          _title('Horários disponíveis'),
          for (final (label, times) in RegisterController.periods) ...[
            Text(label, style: Vv2.t(13, 18, 600, color: Vv2.textSecondary)),
            _chips<String>(
              times,
              (v) => v,
              (v) => _selectedTimes.contains(v),
              (v) => _flip(_selectedTimes, v),
            ),
          ],
        ],
      ),
    );
  }
}

class _PerfilTab extends StatefulWidget {
  const _PerfilTab();

  @override
  State<_PerfilTab> createState() => _PerfilTabState();
}

class _PerfilTabState extends State<_PerfilTab> {
  final _docsKey = GlobalKey();
  Worker? _docsWorker;

  void _scrollToDocsIfRequested() {
    final c = Get.find<HomeController>();
    if (!c.docsFocusPending) return;
    final ctx = _docsKey.currentContext;
    if (ctx == null) return;
    c.docsFocusPending = false;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        alignment: 0.05);
  }

  @override
  void initState() {
    super.initState();
    final c = Get.find<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDocsIfRequested());
    _docsWorker = ever(c.docsFocus, (_) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToDocsIfRequested());
    });
  }

  @override
  void dispose() {
    _docsWorker?.dispose();
    super.dispose();
  }

  void _showEditProfileSheet(BuildContext context) {
    showVvSheet<void>(context, (_) => const _EditProfileSheet());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Vv2.canvas,
      body: Column(
        children: [
          VvPageHeader(
            'Meu Perfil',
            action: TextButton(
              onPressed: () => _showEditProfileSheet(context),
              style: TextButton.styleFrom(
                backgroundColor: Vv2.surface,
                minimumSize: const Size(0, Vv2.tapMin),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: const StadiumBorder(),
              ),
              child: Text('Editar',
                  style: Vv2.t(14, 20, 700, color: Vv2.primary)),
            ),
          ),
          Expanded(
            child: Theme(
              data: vvScreenTheme(context),
              child: DefaultTextStyle.merge(
                style: const TextStyle(fontFamily: Vv2.fontFamily),
                child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
            Vv2.gutter, Vv2.gutter, Vv2.gutter, 32),
        child: Column(
          children: [
            // Avatar
            Center(
              child: Column(
                children: [
                  Obx(() {
                    final c = Get.find<HomeController>();
                    final photoUrl = c.professionalPhotoUrl.value;
                    final uploading = c.isUploadingPhoto.value;
                    ImageProvider? img;
                    if (photoUrl.isNotEmpty) {
                      try {
                        img = photoUrl.startsWith('data:image')
                            ? MemoryImage(base64Decode(photoUrl.split(',').last))
                            : NetworkImage(photoUrl) as ImageProvider;
                      } catch (_) {
                        img = null;
                      }
                    }
                    final side = (MediaQuery.sizeOf(context).width - 40)
                        .clamp(160.0, 280.0);
                    return Semantics(
                      button: true,
                      label: img == null
                          ? 'Adicionar foto de perfil'
                          : 'Trocar foto de perfil',
                      child: GestureDetector(
                        onTap: uploading ? null : c.pickAndUploadPhoto,
                        child: SizedBox(
                          width: side,
                          height: side,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(Vv2.rOverlay),
                                  child: img != null
                                      ? Image(
                                          image: img,
                                          fit: BoxFit.cover,
                                          filterQuality: FilterQuality.high,
                                          gaplessPlayback: true,
                                        )
                                      : Container(
                                          color: Vv2.primaryContainer,
                                          child: const Center(
                                            child: VvIcon(VvFn.userFallback,
                                                size: 72, color: Vv2.primary),
                                          ),
                                        ),
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  width: Vv2.tapMin,
                                  height: Vv2.tapMin,
                                  decoration: BoxDecoration(
                                    color: Vv2.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Vv2.surface, width: 3),
                                  ),
                                  child: uploading
                                      ? const Padding(
                                          padding: EdgeInsets.all(12),
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: Colors.white))
                                      : const Center(
                                          child: VvIcon(VvFn.camera,
                                              size: 22, color: Vv2.onPrimary)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  Obx(() {
                    final name = Get.find<HomeController>().professionalName.value;
                    return Text(
                      name.isEmpty ? (FirebaseAuth.instance.currentUser?.displayName ?? 'Profissional') : name,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Vv2.text));
                  }),
                  Obx(() {
                    final c = Get.find<HomeController>();
                    final cats = c.professionalCategories.join(', ');
                    final crmv = c.professionalCrmv.value;
                    final sub = [if (cats.isNotEmpty) cats, if (crmv.isNotEmpty) crmv].join(' · ');
                    return Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: Vv2.gutter),
                      child: Text(sub,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 14, color: Vv2.textSecondary)),
                    );
                  }),
                  const SizedBox(height: 8),
                  Obx(() {
                    final ctrl = Get.find<HomeController>();
                    final r = ctrl.rating.value;
                    final n = ctrl.totalReviews.value;
                    if (n == 0) return const SizedBox.shrink();
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_rounded,
                            color: Color(0xFFF59E0B), size: 18),
                        const SizedBox(width: 4),
                        Text(r.toStringAsFixed(1),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Vv2.text)),
                        const SizedBox(width: 4),
                        Text('($n avaliação${n == 1 ? '' : 'ões'})',
                            style: const TextStyle(
                                color: Vv2.textSecondary,
                                fontSize: 14)),
                      ],
                    );
                  }),
                  const SizedBox(height: 10),
                  Obx(() => _ProfileStatusBadge(
                      status:
                          Get.find<HomeController>().accountStatus.value)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Bio
            Obx(() {
              final bio = Get.find<HomeController>().professionalBio.value;
              if (bio.isEmpty) return const SizedBox.shrink();
              return Column(
                children: [
                  _InfoCard(
                    title: 'Sobre mim',
                    child: Text(bio,
                        style: const TextStyle(
                            fontSize: 14, color: Vv2.textSecondary, height: 1.5)),
                  ),
                  const SizedBox(height: 14),
                ],
              );
            }),

            // Espécies atendidas
            Obx(() {
              final species = Get.find<HomeController>().animalSpecies;
              if (species.isEmpty) return const SizedBox.shrink();
              const labels = {
                'dog': '🐶 Cão',
                'cat': '🐱 Gato',
                'bird': '🐦 Ave',
                'rabbit': '🐰 Coelho',
                'rodent': '🐹 Roedor',
                'reptile': '🦎 Réptil',
                'fish': '🐟 Peixe',
                'exotic': '🦜 Exótico',
              };
              return Column(
                children: [
                  _InfoCard(
                    title: 'Espécies atendidas',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: species
                          .map((s) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Vv2.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Vv2.primary.withValues(alpha: 0.3)),
                                ),
                                child: Text(labels[s] ?? s,
                                    style: const TextStyle(fontSize: 13, color: Vv2.primary, fontWeight: FontWeight.w500)),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              );
            }),

            // Contato
            Obx(() {
              final c = Get.find<HomeController>();
              return _InfoCard(
                title: 'Contato',
                child: Column(
                  children: [
                    _ProfileRow(icon: Icons.email_outlined, text: c.professionalEmail.value.isEmpty ? '—' : c.professionalEmail.value),
                    if (c.professionalPhone.value.isNotEmpty) ...[
                      const Divider(height: 20),
                      _ProfileRow(icon: Icons.phone_outlined, text: c.professionalPhone.value),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: 14),

            // Disponibilidade
            Obx(() {
              final c = Get.find<HomeController>();
              final days = c.professionalDays.join(', ');
              final times = c.professionalTimes;
              final timeRange = times.isEmpty ? '' : '${times.first} – ${times.last}';
              if (days.isEmpty && timeRange.isEmpty) return const SizedBox.shrink();
              return Column(
                children: [
                  _InfoCard(
                    title: 'Disponibilidade',
                    child: Column(
                      children: [
                        if (days.isNotEmpty)
                          _ProfileRow(icon: Icons.calendar_today_outlined, text: days),
                        if (days.isNotEmpty && timeRange.isNotEmpty)
                          const Divider(height: 20),
                        if (timeRange.isNotEmpty)
                          _ProfileRow(icon: Icons.schedule_outlined, text: timeRange),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              );
            }),
            const SizedBox(height: 14),

            // Área de atuação
            Obx(() {
              final resumo =
                  Get.find<HomeController>().areaAtuacaoResumo.value;
              return _InfoCard(
                title: 'Área de atuação',
                child: InkWell(
                  onTap: () async {
                    await Get.toNamed(Routes.serviceArea);
                    Get.find<HomeController>().reloadAreaAtuacao();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: Vv2.tapMin),
                    child: Row(
                    children: [
                      Icon(
                        resumo.isEmpty
                            ? Icons.add_location_alt_outlined
                            : Icons.location_on_outlined,
                        size: 18,
                        color: resumo.isEmpty
                            ? const Color(0xFF704900)
                            : Vv2.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          resumo.isEmpty
                              ? 'Defina onde você atende para aparecer nas buscas'
                              : resumo,
                          style: TextStyle(
                            fontSize: 14,
                            color: resumo.isEmpty
                                ? const Color(0xFF704900)
                                : Vv2.textSecondary,
                            fontWeight: resumo.isEmpty
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 20, color: Vv2.textSecondary),
                    ],
                  ),
),
                ),
              );
            }),
            const SizedBox(height: 14),

            // Taxa de deslocamento
            Obx(() {
              final c = Get.find<HomeController>();
              final perKm = c.travelModel.value == 'per_km';
              return _InfoCard(
                title: 'Taxa de deslocamento',
                child: InkWell(
                  onTap: () async {
                    await Get.to(() => const TravelSettingsView());
                    c.reloadTravel();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: Vv2.tapMin),
                    child: Row(
                    children: [
                      Icon(
                        perKm ? Icons.route_outlined : Icons.sell_outlined,
                        size: 18,
                        color: Vv2.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          c.travelResumo.value.isEmpty
                              ? 'Escolha entre taxa fixa ou por quilômetro'
                              : c.travelResumo.value,
                          style: const TextStyle(
                              fontSize: 14, color: Vv2.textSecondary),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 20, color: Vv2.textSecondary),
                    ],
                  ),
),
                ),
              );
            }),
            const SizedBox(height: 14),

            const ProfileSecurityCard(),
            const SizedBox(height: 14),

            // Documentos
            Obx(() {
              final c = Get.find<HomeController>();
              final statuses = c.docStatuses;
              return KeyedSubtree(key: _docsKey, child: _InfoCard(
                title: 'Documentos',
                child: Column(
                  children: [
                    _DocItem(
                      label: 'RG / CNH',
                      status: statuses['rg'] ?? 'pending',
                      onTap: () => _showDocSheet(context, 'RG / CNH', 'rg'),
                    ),
                    const Divider(height: 20),
                    _DocItem(
                      label: 'CRMV / Certificação',
                      status: statuses['crmv'] ?? 'pending',
                      onTap: () => _showDocSheet(
                          context, 'CRMV / Certificação', 'crmv'),
                    ),
                  ],
                ),
              ));
            }),
            const SizedBox(height: 14),

            // Termos de Uso (consulta)
            _InfoCard(
              title: 'Legal',
              child: InkWell(
                onTap: () => Get.to(() => const TermsView(readOnly: true)),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(minHeight: Vv2.tapMin),
                  child: const Row(
                  children: [
                    Icon(Icons.description_outlined,
                        size: 18, color: Vv2.textSecondary),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text('Termos de Uso e Política de Privacidade',
                          style: TextStyle(
                              fontSize: 14, color: Vv2.text)),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 20, color: Vv2.textSecondary),
                  ],
                ),
),
              ),
            ),
            const SizedBox(height: 24),

            // Sair
            SizedBox(
              width: double.infinity,
              child: VvPillButton(
                label: 'Sair da conta',
                kind: VvPillKind.dangerOutlined,
                onTap: () => Get.offAllNamed('/login'),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => _showDeleteAccountDialog(context),
                style: TextButton.styleFrom(
                    minimumSize: const Size(0, Vv2.tapMin)),
                child: Text('Encerrar conta',
                    style: Vv2.t(14, 20, 500, color: Vv2.textSecondary)
                        .copyWith(decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ),
      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Encerrar conta (LGPD / Apple 5.1.1(v)) ───────────────────────────

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final go = await vvConfirm(
      context,
      title: 'Encerrar conta',
      message:
          'Isso vai apagar seus dados pessoais e documentos, e cancelar '
          'consultas em aberto (avisando e estornando o tutor, se já pagas). '
          'Consultas já concluídas ficam guardadas de forma anônima só pelo '
          'prazo exigido por lei fiscal. Essa ação não pode ser desfeita.\n\n'
          'Tem certeza que deseja continuar?',
      confirmLabel: 'Continuar',
      cancelLabel: 'Cancelar',
      destructive: true,
    );
    if (go && context.mounted) _confirmDeleteAccount(context);
  }

  // Segunda confirmação (ação destrutiva e irreversível) antes de chamar a
  // Cloud Function de verdade.
  void _confirmDeleteAccount(BuildContext context) {
    final controller = Get.find<HomeController>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (ctx) => Obx(() {
        final busy = controller.isDeletingAccount.value;
        return VvSheet(
          title: 'Tem certeza mesmo?',
          subtitle:
              'Sua conta será encerrada definitivamente e você será desconectado.',
          actions: [
            VvPillButton(
              label: 'Encerrar conta',
              kind: VvPillKind.danger,
              loading: busy,
              onTap: busy
                  ? null
                  : () async {
                      final ok = await controller.deleteAccount();
                      if (!ok && ctx.mounted) Navigator.of(ctx).pop();
                    },
            ),
            VvPillButton(
              label: 'Cancelar',
              kind: VvPillKind.outlined,
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        );
      }),
    );
  }

  void _showDocSheet(BuildContext context, String docName,
      [String docType = 'rg']) {
    Widget option(BuildContext ctx, VvFn icon, String label, ImageSource src) =>
        VvInfoCard(
          label: label,
          leading: VvIcon(icon, size: 24, color: Vv2.primary),
          onTap: () {
            Navigator.of(ctx).pop();
            Get.find<HomeController>().uploadDocument(docType, src);
          },
        );
    showVvSheet<void>(
      context,
      (ctx) => VvSheet(
        title: 'Enviar $docName',
        subtitle:
            'Envie uma foto legível do documento. Será analisado em até 24h.',
        children: [
          option(ctx, VvFn.camera, 'Câmera', ImageSource.camera),
          option(ctx, VvFn.gallery, 'Galeria', ImageSource.gallery),
        ],
      ),
    );
  }
}

class _DocItem extends StatelessWidget {
  final String label, status;
  final VoidCallback onTap;
  const _DocItem(
      {required this.label, required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (chipLabel, kind, icon) = switch (status) {
      'approved' => ('Aprovado', VvStatusKind.success, Icons.check_circle_rounded),
      'submitted' => ('Em análise', VvStatusKind.info, Icons.hourglass_top_rounded),
      'rejected' => ('Reenviar', VvStatusKind.danger, Icons.error_outline_rounded),
      _ => ('Enviar', VvStatusKind.warning, Icons.upload_file_outlined),
    };
    final isApproved = status == 'approved';
    return InkWell(
      onTap: isApproved ? null : onTap,
      borderRadius: BorderRadius.circular(Vv2.rControl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Vv2.tapMin),
        child: Row(
          children: [
            Icon(icon, color: VvStatusChip.colors(kind).$2, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: Vv2.t(14, 20, 500))),
            const SizedBox(width: 8),
            VvStatusChip(chipLabel, kind: kind),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _InfoCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: vvCard(),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Vv2.t(15, 20, 700)),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ProfileRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Vv2.primary),
        const SizedBox(width: 10),
        Expanded(
            child: Text(text,
                style: Vv2.t(14, 20, 400, color: Vv2.textSecondary))),
      ],
    );
  }
}
