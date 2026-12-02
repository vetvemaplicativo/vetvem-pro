part of 'home_view.dart';

/// Painel do sininho: lista as notificações e permite apagar todas.
class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  Future<void> _clearAll(BuildContext context, String uid) async {
    final ok = await vvConfirm(
      context,
      title: 'Excluir notificações?',
      message:
          'Todas as notificações serão apagadas. Isso não afeta os seus pedidos.',
      confirmLabel: 'Excluir',
      cancelLabel: 'Cancelar',
      destructive: true,
    );
    if (!ok) return;
    try {
      final col = FirebaseFirestore.instance
          .collection('notifications')
          .doc(uid)
          .collection('pending');
      final all = await col.get();
      for (var i = 0; i < all.docs.length; i += 400) {
        final batch = FirebaseFirestore.instance.batch();
        for (final d in all.docs.skip(i).take(400)) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
    } catch (_) {
      Get.find<HomeController>().snack(
        title: 'Não foi possível excluir',
        message: 'Verifique sua conexão e tente novamente.',
        icon: Icons.error_outline_rounded,
        color: const Color(0xFFEF4444),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Container(
      decoration: const BoxDecoration(
        color: Vv2.surface,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(Vv2.rOverlay)),
      ),
      child: SafeArea(
        top: false,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: uid == null
              ? null
              : FirebaseFirestore.instance
                  .collection('notifications')
                  .doc(uid)
                  .collection('pending')
                  .orderBy('createdAt', descending: true)
                  .limit(20)
                  .snapshots(),
          builder: (context, snap) {
            final docs = snap.data?.docs ?? const [];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Vv2.brand,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      Vv2.gutter, 16, Vv2.gutter, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Notificações', style: Vv2.t(22, 28, 700)),
                          if (docs.isNotEmpty && uid != null)
                            TextButton.icon(
                              onPressed: () => _clearAll(context, uid),
                              style: TextButton.styleFrom(
                                  minimumSize: const Size(0, Vv2.tapMin)),
                              icon: const VvIcon(VvFn.delete,
                                  size: 20, color: Color(0xFF9B2424)),
                              label: Text('Excluir todas',
                                  style: Vv2.t(14, 20, 600,
                                      color: const Color(0xFF9B2424))),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                if (!snap.hasData)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (docs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                    child: Center(
                      child: Text('Nenhuma notificação por aqui.',
                          textAlign: TextAlign.center,
                          style: Vv2.t(14, 20, 400, color: Vv2.textSecondary)),
                    ),
                  )
                else
                  Flexible(child: _NotificationsList(docs: docs)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NotificationsList extends StatelessWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
  const _NotificationsList({required this.docs});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: docs.length,
      itemBuilder: (_, i) {
        final d = docs[i].data();
        final tipo = d['tipo'] as String? ?? '';
        final (icon, color) = switch (tipo) {
          'novo_agendamento' => (Icons.calendar_today_outlined, Vv2.primary),
          'consulta_expirada' => (Icons.hourglass_disabled_rounded, const Color(0xFF9B2424)),
          _ => (Icons.notifications_outlined, const Color(0xFF704900)),
        };
        return _NotifItem(
          icon: icon,
          color: color,
          title: d['title'] as String? ?? 'VetVem Pro',
          subtitle: d['body'] as String? ?? '',
          time: _timeAgo(d['createdAt']),
        );
      },
    );
  }

  String _timeAgo(dynamic ts) {
    if (ts is! Timestamp) return '';
    final diff = DateTime.now().difference(ts.toDate());
    if (diff.inMinutes < 1) return 'agora';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min atrás';
    if (diff.inHours < 24) return '${diff.inHours}h atrás';
    return '${diff.inDays}d atrás';
  }
}

class _NotifItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle, time;
  const _NotifItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: Vv2.gutter, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(Vv2.rControl),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Vv2.t(14, 20, 700)),
                Text(subtitle,
                    style: Vv2.t(13, 18, 400, color: Vv2.textSecondary)),
                if (time.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(time,
                      style: Vv2.t(12, 16, 400, color: Vv2.textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
