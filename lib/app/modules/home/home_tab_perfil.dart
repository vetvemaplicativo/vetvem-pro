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
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMedium)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboard,
          maxLines: maxLines,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: AppColors.textLight),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

  @override
  Widget build(BuildContext context) {
    final c = Get.find<HomeController>();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Editar perfil',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              const SizedBox(height: 20),
              _EditField(ctrl: _nameCtrl, label: 'Nome completo', icon: Icons.person_outline),
              const SizedBox(height: 14),
              _EditField(ctrl: _phoneCtrl, label: 'Telefone', icon: Icons.phone_outlined, keyboard: TextInputType.phone),
              const SizedBox(height: 14),
              _EditField(ctrl: _crmvCtrl, label: 'CRMV / Certificação', icon: Icons.badge_outlined),
              const SizedBox(height: 14),
              _EditField(ctrl: _bioCtrl, label: 'Sobre mim', icon: Icons.info_outline, maxLines: 4),
              const SizedBox(height: 20),
              const Text('Especialidades que ofereço',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 10),
              Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Get.find<TaxonomyService>().specialtyValues.map((spec) {
                  final selected = _selectedCategories.contains(spec);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (selected) {
                        _selectedCategories.remove(spec);
                      } else {
                        _selectedCategories.add(spec);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
                          width: 1.5,
                        ),
                      ),
                      child: Text(spec,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected ? Colors.white : AppColors.textMedium)),
                    ),
                  );
                }).toList(),
              )),
              const SizedBox(height: 20),
              const Text('Espécies que atendo',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allSpecies.map((sp) {
                  final selected = _selectedSpecies.contains(sp.$1);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (selected) {
                        _selectedSpecies.remove(sp.$1);
                      } else {
                        _selectedSpecies.add(sp.$1);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
                          width: 1.5,
                        ),
                      ),
                      child: Text(sp.$2,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected ? Colors.white : AppColors.textMedium)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Dias disponíveis',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: RegisterController.allDays.map((day) {
                  final selected = _selectedDays.contains(day);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (selected) {
                        _selectedDays.remove(day);
                      } else {
                        _selectedDays.add(day);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 44,
                      height: 36,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(day,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : AppColors.textDark)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Horários disponíveis',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 10),
              ...RegisterController.periods.map((period) {
                final (label, times) = period;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMedium)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: times.map((t) {
                          final selected = _selectedTimes.contains(t);
                          return GestureDetector(
                            onTap: () => setState(() {
                              if (selected) {
                                _selectedTimes.remove(t);
                              } else {
                                _selectedTimes.add(t);
                              }
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected ? AppColors.primary : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Text(t,
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: selected ? Colors.white : AppColors.textDark)),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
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
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: AppColors.primary,
                ),
                child: const Text('Salvar alterações'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _EditProfileSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Meu Perfil',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins')),
        centerTitle: false,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => _showEditProfileSheet(context),
            child: const Text('Editar',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins')),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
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
                          color: AppColors.textDark));
                  }),
                  Obx(() {
                    final c = Get.find<HomeController>();
                    final cats = c.professionalCategories.join(', ');
                    final crmv = c.professionalCrmv.value;
                    final sub = [if (cats.isNotEmpty) cats, if (crmv.isNotEmpty) crmv].join(' · ');
                    return Text(sub.isEmpty ? '' : sub,
                        style: const TextStyle(fontSize: 13, color: AppColors.textMedium));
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
                                color: AppColors.textDark)),
                        const SizedBox(width: 4),
                        Text('($n avaliação${n == 1 ? '' : 'ões'})',
                            style: const TextStyle(
                                color: AppColors.textMedium,
                                fontSize: 13)),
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
                            fontSize: 13, color: AppColors.textMedium, height: 1.5)),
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
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                                ),
                                child: Text(labels[s] ?? s,
                                    style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w500)),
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
                  child: Row(
                    children: [
                      Icon(
                        resumo.isEmpty
                            ? Icons.add_location_alt_outlined
                            : Icons.location_on_outlined,
                        size: 18,
                        color: resumo.isEmpty
                            ? AppColors.accent
                            : AppColors.textMedium,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          resumo.isEmpty
                              ? 'Defina onde você atende para aparecer nas buscas'
                              : resumo,
                          style: TextStyle(
                            fontSize: 13,
                            color: resumo.isEmpty
                                ? AppColors.accent
                                : AppColors.textMedium,
                            fontWeight: resumo.isEmpty
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 20, color: AppColors.textMedium),
                    ],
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
                  child: Row(
                    children: [
                      Icon(
                        perKm ? Icons.route_outlined : Icons.sell_outlined,
                        size: 18,
                        color: AppColors.textMedium,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          c.travelResumo.value.isEmpty
                              ? 'Escolha entre taxa fixa ou por quilômetro'
                              : c.travelResumo.value,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textMedium),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 20, color: AppColors.textMedium),
                    ],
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
                child: const Row(
                  children: [
                    Icon(Icons.description_outlined,
                        size: 18, color: AppColors.textMedium),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text('Termos de Uso e Política de Privacidade',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textDark)),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 20, color: AppColors.textMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Sair
            OutlinedButton.icon(
              onPressed: () => Get.offAllNamed('/login'),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Sair da conta'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => _showDeleteAccountDialog(context),
                child: const Text('Encerrar conta',
                    style: TextStyle(
                        color: AppColors.textMedium,
                        fontSize: 13,
                        decoration: TextDecoration.underline)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── Encerrar conta (LGPD / Apple 5.1.1(v)) ───────────────────────────

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Encerrar conta'),
        content: const Text(
          'Isso vai apagar seus dados pessoais e documentos, e cancelar '
          'consultas em aberto (avisando e estornando o tutor, se já pagas). '
          'Consultas já concluídas ficam guardadas de forma anônima só pelo '
          'prazo exigido por lei fiscal. Essa ação não pode ser desfeita.\n\n'
          'Tem certeza que deseja continuar?',
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Get.back();
              _confirmDeleteAccount(context);
            },
            child: const Text('Continuar',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  // Segunda confirmação (ação destrutiva e irreversível) antes de chamar a
  // Cloud Function de verdade.
  void _confirmDeleteAccount(BuildContext context) {
    final controller = Get.find<HomeController>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tem certeza mesmo?'),
        content: const Text(
          'Sua conta será encerrada definitivamente e você será desconectado.',
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancelar')),
          Obx(() => TextButton(
                onPressed: controller.isDeletingAccount.value
                    ? null
                    : () async {
                        final ok = await controller.deleteAccount();
                        if (!ok && Get.isDialogOpen == true) Get.back();
                      },
                child: controller.isDeletingAccount.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Encerrar conta',
                        style: TextStyle(color: AppColors.error)),
              )),
        ],
      ),
    );
  }

  void _showDocSheet(BuildContext context, String docName, [String docType = 'rg']) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enviar $docName',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark)),
            const SizedBox(height: 6),
            const Text(
              'Envie uma foto legível do documento. Será analisado em até 24h.',
              style: TextStyle(
                  fontSize: 13, color: AppColors.textMedium),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _UploadOption(
                    icon: Icons.camera_alt_outlined,
                    label: 'Câmera',
                    onTap: () {
                      Get.back();
                      Get.find<HomeController>()
                          .uploadDocument(docType, ImageSource.camera);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _UploadOption(
                    icon: Icons.photo_library_outlined,
                    label: 'Galeria',
                    onTap: () {
                      Get.back();
                      Get.find<HomeController>()
                          .uploadDocument(docType, ImageSource.gallery);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _DocItem extends StatelessWidget {
  final String label, status;
  final VoidCallback onTap;
  const _DocItem(
      {required this.label,
      required this.status,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (chipLabel, chipColor, icon) = switch (status) {
      'approved' => ('Aprovado', const Color(0xFF22C55E), Icons.check_circle_rounded),
      'submitted' => ('Em análise', AppColors.primary, Icons.hourglass_top_rounded),
      'rejected' => ('Reenviar', const Color(0xFFEF4444), Icons.error_outline_rounded),
      _ => ('Enviar', const Color(0xFFD97706), Icons.upload_file_outlined),
    };
    final isApproved = status == 'approved';
    return GestureDetector(
      onTap: isApproved ? null : onTap,
      child: Row(
        children: [
          Icon(icon, color: chipColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textDark)),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: chipColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              chipLabel,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: chipColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _UploadOption(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}

// ─── Financeiro: detalhe ──────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _InfoCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark)),
          const SizedBox(height: 12),
          child,
        ],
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
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(text,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textMedium)),
      ],
    );
  }
}
