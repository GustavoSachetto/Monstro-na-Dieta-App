import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../domain/meta_dieta.dart';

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
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Deps.of(context).dieta,
    builder: (context, _) => _conteudo(context),
  );

  Widget _conteudo(BuildContext context) {
    final c = Deps.of(context).dieta;
    final m = c.meta;
    final fatores = [m.proteinaGKg, m.carboGKg, m.gorduraGKg];
    // não sobrescreve o campo que está sendo digitado
    for (var i = 0; i < 3; i++) {
      if (!focos[i].hasFocus) campos[i].text = numero(fatores[i], 2);
    }
    final linhas = [
      ('Proteína', m.proteinaG, const Color(0xFFF2B52B)),
      ('Carboidrato', m.carboG, const Color(0xFF3D96E8)),
      ('Gordura', m.gorduraG, const Color(0xFFEC6A5E)),
    ];
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Referência diária',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Rotulo('Objetivo'),
          Alternador<Objetivo>(
            destacado: true,
            valor: m.objetivo,
            opcoes: [
              for (final o in Objetivo.values) OpcaoAlternador(o, o.rotulo),
            ],
            onChanged: (o) {
              FocusScope.of(context).unfocus();
              c.atualizarMeta(objetivo: o);
            },
          ),
          const Rotulo('Biotipo'),
          Alternador<Biotipo>(
            destacado: true,
            valor: m.biotipo,
            opcoes: [
              for (final b in Biotipo.values) OpcaoAlternador(b, b.rotulo),
            ],
            onChanged: (b) {
              FocusScope.of(context).unfocus();
              c.atualizarMeta(biotipo: b);
            },
          ),
          Text(
            '${m.biotipo.dica}${m.objetivo == Objetivo.custom ? ' Não altera a meta customizada.' : ''}',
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
                      const Text(
                        'Calorias por dia',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'calculado com ${numero(c.avaliacao.pesoKg)} kg · ${c.usuario.sexo == 'F' ? 'feminino' : 'masculino'}'
                        '${m.objetivo == Objetivo.custom ? '' : ' · ${m.biotipo.rotulo.toLowerCase()}'}',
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
