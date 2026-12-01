part of 'home_view.dart';

class _ServicosTab extends StatelessWidget {
  const _ServicosTab();

  void _openService(BuildContext context, HomeController ctrl, {int? index}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ServiceSheet(
        initial: index == null ? null : ctrl.services[index],
        onSave: (input) {
          if (index == null) {
            ctrl.addService(input);
          } else {
            ctrl.updateService(index, input);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Meus Serviços',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins')),
        centerTitle: false,
        elevation: 0,
      ),
      body: Obx(() => ctrl.services.isEmpty
          ? const Center(
              child: Text('Nenhum serviço cadastrado.',
                  style: TextStyle(color: AppColors.textMedium)))
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: ctrl.services.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = ctrl.services[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _openService(context, ctrl, index: i),
                  child: Container(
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
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.medical_services_outlined,
                            color: AppColors.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s['name']!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColors.textDark)),
                            Text(
                                s['price'] != null && s['price']!.isNotEmpty
                                    ? 'R\$ ${s['price']} / ${s['unit']}'
                                    : s['unit'] ?? '',
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600)),
                            if ((s['price'] ?? '').isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  s['perAnimal'] == '1' &&
                                          (s['additionalPrice'] ?? '').isNotEmpty
                                      ? '1º animal R\$ ${s['price']} · adicionais R\$ ${s['additionalPrice']}'
                                      : 'Vários animais: R\$ ${s['price']} cada',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMedium),
                                ),
                              ),
                            if ((s['travelFee'] ?? '').isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  'Deslocamento: R\$ ${s['travelFee']} (fixo por visita)',
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.textMedium),
                                ),
                              ),
                            if (s['travelByKm'] == '1')
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Text(
                                  'Deslocamento: calculado por km',
                                  style: TextStyle(
                                      fontSize: 11, color: AppColors.textMedium),
                                ),
                              ),
                            if ((s['instructions'] ?? '').isNotEmpty)
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Text(
                                  'Com orientações ao tutor',
                                  style: TextStyle(
                                      fontSize: 11, color: AppColors.textMedium),
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.error, size: 20),
                        onPressed: () => ctrl.removeService(i),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  ),
                );
              },
            )),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openService(context, ctrl),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Novo serviço',
            style: TextStyle(color: Colors.white, fontFamily: 'Poppins')),
      ),
    );
  }
}

// ─── Aba Financeiro ───────────────────────────────────────────────────────────
