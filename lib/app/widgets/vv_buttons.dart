import 'package:flutter/material.dart';
import '../theme/vv2/vv_icons.dart';
import '../theme/vv2/vv2_tokens.dart';

const _kBorder = Color(0xFF1558B0);

/// Botão em pílula: variantes degradê (principal), branco com contorno
/// (Google) e preto (Apple). Mantém a largura no estado de carregamento.
enum VvPillKind { primary, outlined, black, danger, dangerOutlined }

class VvPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final VvPillKind kind;
  final Widget? leading;
  final bool loading;
  /// Círculo com seta à direita (CTA de avançar).
  final bool arrow;
  const VvPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.kind = VvPillKind.primary,
    this.leading,
    this.loading = false,
    this.arrow = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = kind == VvPillKind.outlined
        ? Vv2.primary
        : kind == VvPillKind.dangerOutlined
            ? const Color(0xFF9B2424)
            : Colors.white;
    final disabled = onTap == null;
    return Semantics(
      button: true,
      enabled: !disabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: disabled && !loading ? 0.6 : 1,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: arrow
                ? const EdgeInsets.fromLTRB(24, 6, 6, 6)
                : const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              gradient: kind == VvPillKind.primary ? Vv2.ctaGradient : null,
              color: kind == VvPillKind.outlined || kind == VvPillKind.dangerOutlined
                  ? Colors.white
                  : kind == VvPillKind.black
                      ? const Color(0xFF1A1A1A)
                      : kind == VvPillKind.danger
                          ? const Color(0xFF9B2C2C)
                          : null,
              border: kind == VvPillKind.outlined
                  ? Border.all(color: _kBorder)
                  : kind == VvPillKind.dangerOutlined
                      ? Border.all(color: const Color(0xFF9B2424))
                      : null,
              borderRadius: BorderRadius.circular(Vv2.rPill),
            ),
            child: loading
                ? Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: fg),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 12),
                      ],
                      Flexible(
                        fit: arrow ? FlexFit.tight : FlexFit.loose,
                        child: Text(label,
                            textAlign: TextAlign.center,
                            style: Vv2.t(16, 22, 700, color: fg)),
                      ),
                      if (arrow)
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Vv2.surface.withValues(alpha: 0.7),
                            shape: BoxShape.circle,
                          ),
                          child: VvIcon(VvFn.forward, size: 20, color: fg),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

