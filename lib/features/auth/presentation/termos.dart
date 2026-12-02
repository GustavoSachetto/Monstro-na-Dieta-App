import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/l10n/l10n.dart';

/// Mostra os termos e só libera o aceite no fim do texto. Devolve `true` se o
/// usuário aceitar.
Future<bool> lerTermos(BuildContext context, String termos) async =>
    await abrirFolha<bool>(
      context,
      context.l10n.termosDeUso,
      (_) => _Termos(termos),
    ) ??
    false;

class _Termos extends StatefulWidget {
  const _Termos(this.texto);
  final String texto;

  @override
  State<_Termos> createState() => _TermosState();
}

class _TermosState extends State<_Termos> {
  final rolagem = ScrollController();

  /// Já chegou ao fim alguma vez.
  var lido = false;

  @override
  void initState() {
    super.initState();
    rolagem.addListener(_conferir);
    // texto que cabe inteiro na tela já está à vista
    WidgetsBinding.instance.addPostFrameCallback((_) => _conferir());
  }

  @override
  void dispose() {
    rolagem.dispose();
    super.dispose();
  }

  void _conferir() {
    if (lido || !mounted || !rolagem.hasClients) return;
    final p = rolagem.position;
    if (p.pixels >= p.maxScrollExtent - 8) setState(() => lido = true);
  }

  /// Avança quase uma tela, deixando um trecho para não perder o fio.
  void _proximo() {
    final p = rolagem.position;
    rolagem.animateTo(
      (p.pixels + p.viewportDimension * 0.85).clamp(0, p.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.5,
        child: Scrollbar(
          controller: rolagem,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: rolagem,
            padding: const EdgeInsets.only(right: 12),
            child: Text(
              widget.texto,
              style: const TextStyle(
                color: Cores.cinza,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Botao(
        lido ? context.l10n.liEAceito : context.l10n.proximo,
        onTap: lido ? () => Navigator.of(context).pop(true) : _proximo,
      ),
    ],
  );
}

/// Caixa de aceite com a descrição. Marcar sem ter lido abre os termos.
class AceiteDosTermos extends StatelessWidget {
  const AceiteDosTermos({
    super.key,
    required this.termos,
    required this.aceito,
    required this.onChanged,
    this.erro,
  });

  final String termos;
  final bool aceito;
  final ValueChanged<bool> onChanged;
  final String? erro;

  Future<void> _ler(BuildContext context) async {
    FocusScope.of(context).unfocus();
    if (await lerTermos(context, termos)) onChanged(true);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: aceito,
              onChanged: (v) => v == true ? _ler(context) : onChanged(false),
            ),
            Expanded(
              child: InkWell(
                onTap: () => _ler(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        color: Cores.cinza,
                        fontSize: 13,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(text: context.l10n.liEAceitoOs),
                        TextSpan(
                          text: context.l10n.termosDeUso,
                          style: const TextStyle(
                            color: Cores.verde,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        TextSpan(text: context.l10n.incluindoUsoDados),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (erro != null)
          Text(
            erro!,
            style: const TextStyle(color: Cores.vermelho, fontSize: 12),
          ),
      ],
    ),
  );
}
