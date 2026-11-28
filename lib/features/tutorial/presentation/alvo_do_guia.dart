import 'package:material_ui/material_ui.dart';

/// Marca um pedaço da tela para o guia apontar uma seta para ele.
class AlvoDoGuia extends StatefulWidget {
  const AlvoDoGuia(this.nome, {super.key, required this.child});

  final String nome;
  final Widget child;

  static final _abertos = <String, BuildContext>{};

  /// Onde o alvo está na tela agora; nulo se não estiver visível.
  static Rect? posicao(String nome) {
    final contexto = _abertos[nome];
    if (contexto == null || !contexto.mounted) return null;
    final caixa = contexto.findRenderObject();
    if (caixa is! RenderBox || !caixa.attached || !caixa.hasSize) return null;
    return caixa.localToGlobal(Offset.zero) & caixa.size;
  }

  @override
  State<AlvoDoGuia> createState() => _AlvoDoGuiaState();
}

class _AlvoDoGuiaState extends State<AlvoDoGuia> {
  @override
  void initState() {
    super.initState();
    AlvoDoGuia._abertos[widget.nome] = context;
  }

  @override
  void dispose() {
    // a tela nova pode já ter registrado o mesmo nome
    if (AlvoDoGuia._abertos[widget.nome] == context) {
      AlvoDoGuia._abertos.remove(widget.nome);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
