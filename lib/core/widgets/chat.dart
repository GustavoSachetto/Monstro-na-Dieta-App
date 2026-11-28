import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/datas.dart';

/// Peças comuns às telas de conversa.
class Balao extends StatelessWidget {
  const Balao({super.key, required this.meu, required this.child, this.quando});

  /// Do usuário (à direita) ou de quem responde.
  final bool meu;
  final Widget child;

  /// Mostra o horário no canto de baixo.
  final DateTime? quando;

  @override
  Widget build(BuildContext context) => Align(
    alignment: meu ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      constraints: const BoxConstraints(maxWidth: 300),
      decoration: BoxDecoration(
        color: meu ? Cores.verde : Cores.campo,
        borderRadius: BorderRadius.circular(18),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: meu ? Colors.white : Cores.texto, height: 1.4),
        child: quando == null
            ? child
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  child,
                  const SizedBox(height: 3),
                  // o horário fica fora do texto copiado
                  SelectionContainer.disabled(
                    child: Text(
                      horaDe(quando!),
                      style: TextStyle(
                        color: meu ? Colors.white70 : Cores.cinza,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}

class _SeparadorDia extends StatelessWidget {
  const _SeparadorDia(this.dia);
  final String dia;

  @override
  Widget build(BuildContext context) => SelectionContainer.disabled(
    child: Center(
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Cores.campo,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          dia,
          style: const TextStyle(
            color: Cores.cinza,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

/// As mensagens em ordem, com um separador a cada dia novo.
List<Widget> separadosPorDia<T>(
  Iterable<T> mensagens, {
  required DateTime Function(T) quando,
  required Widget Function(T) item,
}) {
  final itens = <Widget>[];
  String? dia;
  for (final m in mensagens) {
    final rotulo = rotuloDoDia(quando(m));
    if (rotulo != dia) itens.add(_SeparadorDia(dia = rotulo));
    itens.add(item(m));
  }
  return itens;
}
