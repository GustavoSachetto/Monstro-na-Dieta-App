import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/responsivo.dart';
import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/ui/widgets/chat.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/widgets/icone.dart';
import '../../../../core/injection/injection.dart';
import '../bloc/suporte_bloc.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Dúvidas e sugestões, em formato de conversa.
class SuportePage extends StatefulWidget {
  const SuportePage({super.key});

  @override
  State<SuportePage> createState() => _SuportePageState();
}

class _SuportePageState extends State<SuportePage> {
  final campo = TextEditingController();
  final _bloc = getIt<SuporteBloc>()..carregar();

  @override
  void dispose() {
    campo.dispose();
    _bloc.close();
    super.dispose();
  }

  Future<void> _enviar() async {
    final texto = campo.text.trim();
    if (texto.isEmpty) return;
    campo.clear();
    await _bloc.enviar(texto, textos.suporteResposta);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<SuporteBloc, SuporteState>(
    bloc: _bloc,
    builder: (context, estado) => Material(
      color: Colors.white,
      child: SafeArea(
        bottom: telaLarga(context),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Titulo(
                    context.l10n.duvidasOuSugestoes,
                    acao: Botao.claro(
                      context.l10n.voltar,
                      icone: 'voltar',
                      compacto: true,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                Expanded(
                  child: SelectionArea(
                    child: ListView(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      children: [
                        ...separadosPorDia(
                          estado.mensagens,
                          quando: (m) => m.criadoEm,
                          item: (m) => Balao(
                            meu: m.doUsuario,
                            quando: m.criadoEm,
                            child: Text(m.texto),
                          ),
                        ).reversed,
                        Balao(
                          meu: false,
                          child: Text(context.l10n.suporteSaudacao),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: campo,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _enviar(),
                          decoration: InputDecoration(
                            hintText: context.l10n.escrevaMensagem,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: context.l10n.enviar,
                        style: IconButton.styleFrom(
                          backgroundColor: Cores.verde,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: _enviar,
                        icon: const Icone('enviar', cor: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
