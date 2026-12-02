import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/responsivo.dart';
import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/chat.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/icone.dart';
import '../domain/suporte_repository.dart';
import '../../../core/l10n/l10n.dart';

/// Dúvidas e sugestões, em formato de conversa.
class SuportePage extends StatefulWidget {
  const SuportePage({super.key});

  @override
  State<SuportePage> createState() => _SuportePageState();
}

class _SuportePageState extends State<SuportePage> {
  final campo = TextEditingController();
  List<MensagemSuporte> mensagens = const [];
  SuporteRepository? _repo;
  var _enviando = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_repo != null) return;
    _repo = Deps.of(context).suporte;
    _carregar();
  }

  @override
  void dispose() {
    campo.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final lidas = await _repo!.mensagens();
    if (mounted) setState(() => mensagens = lidas);
  }

  Future<void> _enviar() async {
    final texto = campo.text.trim();
    if (texto.isEmpty || _enviando) return;
    _enviando = true;
    campo.clear();
    final resposta = textos.suporteResposta;
    for (final (doUsuario, fala) in [(true, texto), (false, resposta)]) {
      await _repo!.adicionar(
        MensagemSuporte(
          doUsuario: doUsuario,
          texto: fala,
          criadoEm: DateTime.now(),
        ),
      );
    }
    _enviando = false;
    await _carregar();
  }

  @override
  Widget build(BuildContext context) => Material(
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
                        mensagens,
                        quando: (m) => m.criadoEm,
                        item: (m) => Balao(
                          meu: m.doUsuario,
                          quando: m.criadoEm,
                          child: Text(m.texto),
                        ),
                      ).reversed,
                      // a saudação fica sempre no começo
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
  );
}
