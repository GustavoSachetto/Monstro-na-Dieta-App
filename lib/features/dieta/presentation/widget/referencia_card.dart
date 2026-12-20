import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/dieta_bloc.dart';
import '../../../../core/ui/l10n/formatadores.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/utils/texto.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../domain/entity/meta_dieta.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Referência diária: gramas por kg × peso.
class ReferenciaCard extends StatefulWidget {
  const ReferenciaCard({super.key});

  @override
  State<ReferenciaCard> createState() => _ReferenciaCardState();
}

class _ReferenciaCardState extends State<ReferenciaCard> {
  final campos = List.generate(3, (_) => TextEditingController());
  final focos = List.generate(3, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in campos) {
      c.dispose();
    }
    for (final f in focos) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<DietaBloc>();
    return _conteudo(context);
  }

  Widget _conteudo(BuildContext context) {
    final c = context.read<DietaBloc>();
    final m = c.meta;
    final fatores = [m.proteinaGKg, m.carboGKg, m.gorduraGKg];
    for (var i = 0; i < 3; i++) {
      if (!focos[i].hasFocus) campos[i].text = numero(fatores[i], 2);
    }
    final linhas = [
      (context.l10n.proteina, m.proteinaG, const Color(0xFFF2B52B)),
      (context.l10n.carboidrato, m.carboG, const Color(0xFF3D96E8)),
      (context.l10n.gordura, m.gorduraG, const Color(0xFFEC6A5E)),
    ];
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.referenciaDiaria,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Rotulo(context.l10n.objetivo),
          Alternador<Objetivo>(
            destacado: true,
            valor: m.objetivo,
            opcoes: [
              for (final o in Objetivo.values)
                OpcaoAlternador(o, _rotuloDoObjetivo(o)),
            ],
            onChanged: (o) {
              FocusScope.of(context).unfocus();
              c.atualizarMeta(objetivo: o);
            },
          ),
          Rotulo(context.l10n.biotipo),
          Alternador<Biotipo>(
            destacado: true,
            valor: m.biotipo,
            opcoes: [
              for (final b in Biotipo.values)
                OpcaoAlternador(b, _rotuloDoBiotipo(b)),
            ],
            onChanged: (b) {
              FocusScope.of(context).unfocus();
              c.atualizarMeta(biotipo: b);
            },
          ),
          Text(
            '${_dicaDoBiotipo(m.biotipo)}${m.objetivo == Objetivo.custom ? context.l10n.naoAlteraCustomizada : ''}',
            style: estiloSub,
          ),
          for (final (i, (nome, gramas, cor)) in linhas.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  CircleAvatar(radius: 4.5, backgroundColor: cor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      nome,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  SizedBox(
                    width: 70,
                    child: TextField(
                      controller: campos[i],
                      focusNode: focos[i],
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (v) {
                        final n = lerNumero(v);
                        if (n == null) return;
                        c.atualizarMeta(
                          proteinaGKg: i == 0 ? n : null,
                          carboGKg: i == 1 ? n : null,
                          gorduraGKg: i == 2 ? n : null,
                        );
                      },
                    ),
                  ),
                  const Text('  g/kg', style: estiloSub),
                  SizedBox(
                    width: 60,
                    child: Text(
                      '$gramas g',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Cores.verde,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF2A9F6C), Cores.verdeEscuro],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.caloriasPorDia,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${context.l10n.calculadoCom(numero(c.avaliacao.pesoKg), (c.usuario.sexo == 'F' ? context.l10n.feminino : context.l10n.masculino).toLowerCase())}'
                        '${m.objetivo == Objetivo.custom ? '' : ' · ${_rotuloDoBiotipo(m.biotipo).toLowerCase()}'}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${m.kcal} kcal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _rotuloDoObjetivo(Objetivo objetivo) => switch (objetivo) {
  Objetivo.massa => textos.objetivoMassa,
  Objetivo.gordura => textos.objetivoGordura,
  Objetivo.custom => textos.objetivoCustom,
};

String _rotuloDoBiotipo(Biotipo biotipo) => switch (biotipo) {
  Biotipo.ecto => textos.biotipoEcto,
  Biotipo.meso => textos.biotipoMeso,
  Biotipo.endo => textos.biotipoEndo,
};

String _dicaDoBiotipo(Biotipo biotipo) => switch (biotipo) {
  Biotipo.ecto => textos.dicaEcto,
  Biotipo.meso => textos.dicaMeso,
  Biotipo.endo => textos.dicaEndo,
};
