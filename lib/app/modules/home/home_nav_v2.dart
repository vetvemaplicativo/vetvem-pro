import 'package:flutter/material.dart';
import '../../theme/vv2/vv_icons.dart';
import '../../theme/vv2/vv2_tokens.dart';

/// Barra de navegação flutuante em pílula (redesign 2.0, opção B do Pro).
class HomeNavV2 extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const HomeNavV2({super.key, required this.currentIndex, required this.onTap});

  static const _items = [
    (VvFn.navHome, 'Início'),
    (VvFn.navAgenda, 'Agenda'),
    (VvFn.navServices, 'Serviços'),
    (VvFn.navFinance, 'Financeiro'),
    (VvFn.navProfile, 'Perfil'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Container(
          constraints: const BoxConstraints(minHeight: 66),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Vv2.surface,
            borderRadius: BorderRadius.circular(Vv2.rPill),
            boxShadow: Vv2.overlayShadow,
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(child: _navItem(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i) {
    final selected = i == currentIndex;
    final (icon, label) = _items[i];
    final color = selected ? Vv2.onPrimaryContainer : Vv2.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Vv2.rPill),
        onTap: () => onTap(i),
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? Vv2.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(Vv2.rPill),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VvIcon(icon, size: 24, color: color),
              const SizedBox(height: 2),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Vv2.t(11, 16, selected ? 700 : 600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
