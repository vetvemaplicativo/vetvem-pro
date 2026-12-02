import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/vv2/vv2_tokens.dart';
import '../../widgets/vv_page.dart';
import 'calc_engine.dart';

const calcEntryDisclaimer =
    'O VetVem Calc é uma ferramenta de apoio matemático para médicos-veterinários. Não fornece diagnóstico, '
    'prescrição, posologia ou protocolo terapêutico. Todos os parâmetros devem ser definidos e conferidos pelo profissional.';

const calcResultDisclaimer =
    'Cálculo matemático baseado exclusivamente nos valores informados. Confira os parâmetros antes do uso clínico.';

/// Página padrão das calculadoras: título, formulário rolável.
class CalcScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const CalcScaffold({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: vvScreenTheme(context),
      child: Scaffold(
        backgroundColor: Vv2.canvas,
        body: Column(
          children: [
            VvPageHeader(title, back: true),
            Expanded(
              child: SafeArea(
                top: false,
                child: DefaultTextStyle.merge(
                  style: const TextStyle(
                      fontFamily: Vv2.fontFamily, color: Vv2.text),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                        Vv2.gutter, Vv2.gutter, Vv2.gutter, 32),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: children,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Campo numérico com a unidade SEMPRE visível ao lado (seletor), nunca só como placeholder.
class CalcField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final List<CalcUnit> units;
  final CalcUnit unit;
  final ValueChanged<CalcUnit> onUnit;
  final String? hint;
  final bool optional;
  const CalcField({
    super.key,
    required this.label,
    required this.controller,
    required this.units,
    required this.unit,
    required this.onUnit,
    this.hint,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(optional ? '$label (opcional)' : label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Vv2.text)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: label,
                  textField: true,
                  child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  style: Vv2.t(20, 28, 600),
                  decoration: InputDecoration(
                    hintText: hint,
                  ),
                ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                constraints: const BoxConstraints(minHeight: Vv2.fieldMin),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Vv2.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Vv2.divider),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<CalcUnit>(
                    value: unit,
                    itemHeight: null,
                    items: [
                      for (final u in units)
                        DropdownMenuItem(value: u, child: Text(u.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                    ],
                    onChanged: (u) {
                      if (u != null) onUnit(u);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Mensagem de erro de validação, em texto (não depende só de cor).
class CalcErrorBox extends StatelessWidget {
  final String message;
  const CalcErrorBox(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF9B2424).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF9B2424).withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: const Color(0xFF9B2424), size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text('Atenção: $message', style: const TextStyle(fontSize: 14, color: Vv2.text))),
        ],
      ),
    );
  }
}

/// Resultado em destaque + passos usados no cálculo + aviso.
class CalcResultBox extends StatelessWidget {
  final String headline; // ex.: "2 mL"
  final String headlineLabel; // ex.: "Volume calculado"
  final String? alsoAs;
  final List<String> steps;
  const CalcResultBox({
    super.key,
    required this.headline,
    required this.headlineLabel,
    this.alsoAs,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Vv2.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Vv2.primary.withValues(alpha: 0.4), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x141A1A2E), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(headlineLabel, style: const TextStyle(fontSize: 13, color: Vv2.textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Semantics(
            label: '$headlineLabel: $headline',
            child: Text(headline, key: const Key('calc_result'), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Vv2.primary)),
          ),
          if (alsoAs != null) ...[
            const SizedBox(height: 2),
            Text('= $alsoAs', style: const TextStyle(fontSize: 14, color: Vv2.textSecondary)),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          for (final s in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(s, style: const TextStyle(fontSize: 14, color: Vv2.text)),
            ),
          const SizedBox(height: 8),
          const Text(calcResultDisclaimer, style: TextStyle(fontSize: 12, color: Vv2.textSecondary, height: 1.35)),
        ],
      ),
    );
  }
}

class CalcActions extends StatelessWidget {
  final VoidCallback onCalculate;
  final VoidCallback onClear;
  final String calculateLabel;
  const CalcActions({super.key, required this.onCalculate, required this.onClear, this.calculateLabel = 'Calcular'});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: onCalculate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Vv2.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: const StadiumBorder(),
              ),
              child: Text(calculateLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            onPressed: onClear,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(96, 52),
              foregroundColor: Vv2.primary,
              side: const BorderSide(color: Vv2.primary),
              shape: const StadiumBorder(),
            ),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
  }
}
