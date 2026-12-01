part of 'home_view.dart';

/// Painel do sininho: lista as notificações e permite apagar todas.
class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet();

  Future<void> _clearAll(BuildContext context, String uid) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir notificações?'),
        content: const Text('Todas as notificações serão apagadas. Isso não afeta os seus pedidos.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir', style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
    if (ok != true) return;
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
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_rounded, color: AppColors.primary),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('Notificações',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark)),
                      ),
                      if (docs.isNotEmpty && uid != null)
                        InkWell(
                          onTap: () => _clearAll(context, uid),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.delete_outline_rounded,
                                    size: 18, color: Color(0xFFEF4444)),
                                SizedBox(width: 4),
                                Text('Excluir todas',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFEF4444))),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (!snap.hasData)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (docs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 32, 24, 32),
                    child: Center(
                      child: Text('Nenhuma notificação por aqui.',
                          style: TextStyle(fontSize: 13, color: AppColors.textMedium)),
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
          'novo_agendamento' => (Icons.calendar_today_outlined, AppColors.primary),
          'consulta_expirada' => (Icons.hourglass_disabled_rounded, const Color(0xFFEF4444)),
          _ => (Icons.notifications_outlined, const Color(0xFFF59E0B)),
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
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark)),
      subtitle: Text(subtitle,
          style: const TextStyle(
              fontSize: 12, color: AppColors.textMedium)),
      trailing: Text(time,
          style: const TextStyle(
              fontSize: 11, color: AppColors.textLight)),
    );
  }
}
