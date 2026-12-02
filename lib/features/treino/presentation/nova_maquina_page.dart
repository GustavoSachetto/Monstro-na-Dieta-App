import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/comuns.dart';
import '../domain/modelos_treino.dart';
import '../../../core/l10n/l10n.dart';

class NovaMaquinaPage extends StatefulWidget {
  const NovaMaquinaPage(this.foto, {super.key});

  /// Nula no cadastro sem foto.
  final Uint8List? foto;

  @override
  State<NovaMaquinaPage> createState() => _NovaMaquinaPageState();
}

class _NovaMaquinaPageState extends State<NovaMaquinaPage> {
  final nome = TextEditingController();
  var grupo = 'Peito';
  String? erro;
  var _sugerido = false;

  @override
  void dispose() {
    nome.dispose();
    super.dispose();
  }

  void _escolher((String, String) modelo) => setState(() {
    nome.text = modelo.$1;
    grupo = modelo.$2;
    erro = null;
  });

  Widget _chips(
    Iterable<String> opcoes,
    String atual,
    ValueChanged<String> onTap, {
    String Function(String)? rotulo,
  }) => Wrap(
    spacing: 7,
    runSpacing: 4,
    children: [
      for (final o in opcoes)
        ChoiceChip(
          label: Text(rotulo?.call(o) ?? o),
          selected: o == atual,
          showCheckmark: false,
          selectedColor: Cores.verde,
          labelStyle: TextStyle(color: o == atual ? Colors.white : Cores.texto),
          onSelected: (_) => onTap(o),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final c = Deps.of(context).treino;
    final foto = widget.foto;
    if (!_sugerido && foto != null) {
      _sugerido = true;
      // sugestão de exemplo: a primeira do catálogo que ainda não está na academia
      final livre = catalogoMaquinas
          .where((m) => !c.maquinas.any((x) => x.nome == m.$1))
          .firstOrNull;
      if (livre != null) {
        nome.text = livre.$1;
        grupo = livre.$2;
      }
    }
    return Scaffold(
      body: Tela(
        children: [
          TituloComVoltar(
            foto == null ? context.l10n.novaMaquina : context.l10n.queMaquina,
          ),
          if (foto != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(foto, height: 220, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),
            Aviso(context.l10n.exemploMaquina),
          ],
          _chips(
            catalogoMaquinas.map((m) => m.$1),
            nome.text,
            (n) => _escolher(catalogoMaquinas.firstWhere((m) => m.$1 == n)),
          ),
          const SizedBox(height: 12),
          Campo(context.l10n.nome, controller: nome, erro: erro),
          Rotulo(context.l10n.grupoMuscular),
          _chips(
            gruposMusculares,
            grupo,
            (g) => setState(() => grupo = g),
            rotulo: nomeDoGrupo,
          ),
          const SizedBox(height: 14),
          Botao(
            context.l10n.adicionarAoCatalogo,
            onTap: () async {
              final navegador = Navigator.of(context);
              final falha = await c.adicionarMaquina(nome.text, grupo, foto);
              if (falha == null) {
                navegador.pop();
              } else if (mounted) {
                setState(() => erro = falha);
              }
            },
          ),
        ],
      ),
    );
  }
}
