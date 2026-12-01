import 'package:flutter/material.dart';
import '../theme/vv2/vv2_tokens.dart';

enum VvStatusKind { success, warning, danger, info, neutral }

/// Selo de status (Design System): rótulo curto em par bg/fg semântico.
class VvStatusChip extends StatelessWidget {
  final String label;
  final VvStatusKind kind;
  const VvStatusChip(this.label, {super.key, this.kind = VvStatusKind.neutral});

  static (Color, Color) colors(VvStatusKind k) => switch (k) {
        VvStatusKind.success => (Vv2.successBg, Vv2.successFg),
        VvStatusKind.warning => (const Color(0xFFFFF4D8), const Color(0xFF704900)),
        VvStatusKind.danger => (const Color(0xFFFDECEB), const Color(0xFF9B2424)),
        VvStatusKind.info => (const Color(0xFFEAF3FF), const Color(0xFF174C86)),
        VvStatusKind.neutral => (const Color(0xFFF1F3F5), const Color(0xFF505968)),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colors(kind);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Vv2.rPill)),
      child: Text(label, style: Vv2.t(12, 16, 600, color: fg)),
    );
  }
}
