part of 'home_view.dart';

class _ServicosTab extends StatelessWidget {
  const _ServicosTab();

  void _openService(BuildContext context, HomeController ctrl, {int? index}) {
    showVvSheet<void>(
      context,
      (_) => ServiceSheet(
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
      backgroundColor: Vv2.canvas,
      body: Column(
        children: [
          const VvPageHeader('Meus Serviços'),
          Expanded(
            child: Obx(() => ctrl.services.isEmpty
          ? Center(
              child: Text('Nenhum serviço cadastrado.',
                  style: Vv2.t(14, 20, 400, color: Vv2.textSecondary)))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  Vv2.gutter, Vv2.gutter, Vv2.gutter, 96),
              itemCount: ctrl.services.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = ctrl.services[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(Vv2.rCard),
                  onTap: () => _openService(context, ctrl, index: i),
                  child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: vvCard(),
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(fontFamily: Vv2.fontFamily),
                    child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Vv2.primaryContainer,
                          borderRadius: BorderRadius.circular(Vv2.rControl),
                        ),
                        child: const Icon(Icons.medical_services_outlined,
                            color: Vv2.primary, size: 20),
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
                                    color: Vv2.text)),
                            Text(
                                s['price'] != null && s['price']!.isNotEmpty
                                    ? 'R\$ ${s['price']} / ${s['unit']}'
                                    : s['unit'] ?? '',
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: Vv2.primary,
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
                                      fontSize: 12,
                                      color: Vv2.textSecondary),
                                ),
                              ),
                            if ((s['travelFee'] ?? '').isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  'Deslocamento: R\$ ${s['travelFee']} (fixo por visita)',
                                  style: const TextStyle(
                                      fontSize: 12, color: Vv2.textSecondary),
                                ),
                              ),
                            if (s['travelByKm'] == '1')
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Text(
                                  'Deslocamento: calculado por km',
                                  style: TextStyle(
                                      fontSize: 12, color: Vv2.textSecondary),
                                ),
                              ),
                            if ((s['instructions'] ?? '').isNotEmpty)
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Text(
                                  'Com orientações ao tutor',
                                  style: TextStyle(
                                      fontSize: 12, color: Vv2.textSecondary),
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Excluir serviço',
                        icon: const VvIcon(VvFn.delete,
                            size: 20, color: Color(0xFF9B2424)),
                        onPressed: () => ctrl.removeService(i),
                        constraints: const BoxConstraints(
                            minWidth: Vv2.tapMin, minHeight: Vv2.tapMin),
                      ),
                    ],
                  ),
                  ),
                  ),
                );
              },
            )),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openService(context, ctrl),
        backgroundColor: Vv2.primary,
        icon: const VvIcon(VvFn.add, size: 20, color: Vv2.onPrimary),
        label: Text('Novo serviço',
            style: Vv2.t(15, 20, 700, color: Vv2.onPrimary)
                .copyWith(letterSpacing: 0)),
      ),
    );
  }
}

// ─── Aba Financeiro ───────────────────────────────────────────────────────────
