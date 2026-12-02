import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'icone.dart';
import '../l10n/l10n.dart';

const estiloSub = TextStyle(fontSize: 12, color: Cores.cinza, height: 1.5);

/// Lista rolável padrão de uma aba (com folga para o botão do Tonhão).
class Tela extends StatelessWidget {
  const Tela({super.key, required this.children, this.larga = false});
  final List<Widget> children;

  /// Abas principais: em tablets usam bem mais que a largura de um formulário.
  final bool larga;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: larga ? 1000 : 520),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: children,
        ),
      ),
    ),
  );
}

/// Título da aba: mesma altura com ou sem botão ao lado.
class Titulo extends StatelessWidget {
  const Titulo(this.texto, {super.key, this.acao});
  final String texto;
  final Widget? acao;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                texto,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          ?acao,
        ],
      ),
    ),
  );
}

class BotaoEditar extends StatelessWidget {
  const BotaoEditar({super.key, required this.editando, required this.onTap});
  final bool editando;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Botao(
    editando ? context.l10n.pronto : context.l10n.editar,
    icone: editando ? 'ok' : 'lapis',
    cor: editando ? Cores.verde : Cores.verdeClaro,
    corTexto: editando ? Colors.white : Cores.verde,
    compacto: true,
    onTap: onTap,
  );
}

class Botao extends StatelessWidget {
  const Botao(
    this.texto, {
    super.key,
    required this.onTap,
    this.icone,
    this.cor = Cores.verde,
    this.corTexto = Colors.white,
    this.compacto = false,
  });

  /// Versão clara, para ações secundárias.
  const Botao.claro(
    this.texto, {
    super.key,
    required this.onTap,
    this.icone,
    this.compacto = false,
  }) : cor = Cores.verdeClaro,
       corTexto = Cores.verde;

  final String texto;
  final VoidCallback? onTap;
  final String? icone;
  final Color cor, corTexto;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final conteudo = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: compacto ? 9 : 13,
      ),
      child: Row(
        mainAxisSize: compacto ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icone != null) ...[
            Icone(icone!, tamanho: 17, cor: corTexto),
            const SizedBox(width: 7),
          ],
          Flexible(
            child: Text(
              texto,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: corTexto,
                fontWeight: FontWeight.w700,
                fontSize: compacto ? 13 : 15,
              ),
            ),
          ),
        ],
      ),
    );
    return Material(
      color: onTap == null ? cor.withValues(alpha: .45) : cor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: compacto
            ? conteudo
            : ConstrainedBox(
                constraints: const BoxConstraints(minHeight: alturaPadrao),
                child: conteudo,
              ),
      ),
    );
  }
}

/// Largura total e borda tracejada: ação alternativa dentro de um cartão.
class BotaoTracejado extends StatelessWidget {
  const BotaoTracejado(
    this.texto, {
    super.key,
    required this.onTap,
    this.icone,
  });
  final String texto;
  final VoidCallback onTap;
  final String? icone;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _BordaTracejada(),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icone != null) ...[
                Icone(icone!, tamanho: 18, cor: Cores.verde),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Cores.verde,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BordaTracejada extends CustomPainter {
  const _BordaTracejada();

  @override
  void paint(Canvas canvas, Size size) {
    final contorno = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(.75),
          const Radius.circular(14),
        ),
      );
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFFBCD9CA);
    for (final trecho in contorno.computeMetrics()) {
      for (var d = 0.0; d < trecho.length; d += 9) {
        canvas.drawPath(trecho.extractPath(d, d + 5), pincel);
      }
    }
  }

  @override
  bool shouldRepaint(_BordaTracejada antigo) => false;
}

/// Cabeçalho das telas internas: o título com o Voltar ao lado.
class TituloComVoltar extends StatelessWidget {
  const TituloComVoltar(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Titulo(
    texto,
    acao: Botao.claro(
      context.l10n.voltar,
      icone: 'voltar',
      compacto: true,
      onTap: () => Navigator.of(context).pop(),
    ),
  );
}

class Cartao extends StatelessWidget {
  const Cartao({
    super.key,
    required this.child,
    this.borda = Cores.borda,
    this.cor = Colors.white,
  });
  final Widget child;
  final Color borda, cor;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: cor,
      border: Border.all(color: borda),
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );
}

class OpcaoAlternador<T> {
  const OpcaoAlternador(this.valor, this.rotulo, {this.icone, this.contador});
  final T valor;
  final String rotulo;
  final String? icone;
  final int? contador;
}

/// Botões lado a lado no lugar de um select.
class Alternador<T> extends StatelessWidget {
  const Alternador({
    super.key,
    required this.opcoes,
    required this.valor,
    required this.onChanged,
    this.destacado = false,
    this.marcar,
  });

  /// Envolve cada opção, para o guia saber onde ela está.
  final Widget Function(T valor, Widget opcao)? marcar;

  final List<OpcaoAlternador<T>> opcoes;
  final T? valor;
  final ValueChanged<T> onChanged;

  /// Marcação em verde (formulários); senão, em branco (abas).
  final bool destacado;

  static const _duracao = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final escolhida = opcoes.indexWhere((o) => o.valor == valor);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Cores.campo,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // um só bloco, que desliza até a opção escolhida
          if (escolhida >= 0)
            Positioned.fill(
              child: AnimatedAlign(
                duration: _duracao,
                curve: Curves.easeOutCubic,
                alignment: Alignment(
                  opcoes.length < 2
                      ? 0
                      : -1 + 2 * escolhida / (opcoes.length - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / opcoes.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: destacado ? Cores.verde : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final o in opcoes)
                  Expanded(
                    child: marcar?.call(o.valor, _botao(o)) ?? _botao(o),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _botao(OpcaoAlternador<T> o) {
    final ligado = o.valor == valor;
    final cor = ligado ? (destacado ? Colors.white : Cores.verde) : Cores.cinza;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(o.valor),
      child: Semantics(
        button: true,
        selected: ligado,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
          alignment: Alignment.center,
          // texto e ícone mudam de cor junto com o deslizar
          child: TweenAnimationBuilder<Color?>(
            duration: _duracao,
            tween: ColorTween(end: cor),
            builder: (_, tom, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (o.icone != null) ...[
                  Icone(o.icone!, tamanho: 17, cor: tom),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    o.rotulo,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: tom,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                if (o.contador != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x12000000),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${o.contador}',
                      style: TextStyle(fontSize: 11, color: tom),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Rotulo extends StatelessWidget {
  const Rotulo(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Cores.cinza,
      ),
    ),
  );
}

class Campo extends StatelessWidget {
  const Campo(
    this.rotulo, {
    super.key,
    required this.controller,
    this.numerico = false,
    this.dica,
    this.onChanged,
    this.erro,
  });

  final String rotulo;
  final TextEditingController controller;
  final bool numerico;
  final String? dica;
  final ValueChanged<String>? onChanged;
  final String? erro;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Rotulo(rotulo),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: numerico
              ? const TextInputType.numberWithOptions(decimal: true)
              : null,
          inputFormatters: numerico
              ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))]
              : null,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          decoration: InputDecoration(
            hintText: dica,
            errorText: erro,
            errorMaxLines: 2,
          ),
        ),
      ],
    ),
  );
}

/// Mostra e esconde com transição (modo de edição).
class Revelar extends StatelessWidget {
  const Revelar({super.key, required this.visivel, required this.child});
  final bool visivel;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
    alignment: Alignment.topCenter,
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: visivel ? child : const SizedBox(width: double.infinity),
    ),
  );
}

class Aviso extends StatelessWidget {
  const Aviso(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: Cores.aviso,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Cores.avisoTexto,
      ),
    ),
  );
}

class Vazio extends StatelessWidget {
  const Vazio(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Center(
      child: Text(texto, textAlign: TextAlign.center, style: estiloSub),
    ),
  );
}

/// Etiquetas de proteína, carboidrato e gordura.
class SelosMacros extends StatelessWidget {
  const SelosMacros({
    super.key,
    required this.p,
    required this.c,
    required this.g,
  });
  final String p, c, g;

  Widget _selo(String texto, int fundo, int cor) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: Color(fundo),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      texto,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Color(cor),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 5,
    runSpacing: 4,
    children: [
      _selo('${context.l10n.seloProteina} $p', 0xFFFFF1CC, 0xFF7A5600),
      _selo('${context.l10n.seloCarbo} $c', 0xFFDCEEFF, 0xFF14528A),
      _selo('${context.l10n.seloGordura} $g', 0xFFFFE3E0, 0xFF9B342B),
    ],
  );
}

/// Painel que sobe de baixo.
Future<T?> abrirFolha<T>(
  BuildContext context,
  String titulo,
  WidgetBuilder construir,
) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxWidth: 430,
      maxHeight: MediaQuery.sizeOf(context).height * .85,
    ),
    builder: (folha) => Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(folha).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: folha.l10n.fechar,
                onPressed: () => Navigator.of(folha).pop(),
                icon: const Text('×', style: TextStyle(fontSize: 22)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Flexible(child: SingleChildScrollView(child: construir(folha))),
        ],
      ),
    ),
  );
}

/// Senha oculta, com o olho para mostrar ou esconder.
class CampoSenha extends StatefulWidget {
  const CampoSenha({
    super.key,
    required this.controller,
    this.erro,
    this.onSubmitted,
    this.autofillHints,
    this.dica,
  });

  final TextEditingController controller;
  final String? erro;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final String? dica;

  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  var esconder = true;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    obscureText: esconder,
    autofillHints: widget.autofillHints,
    onSubmitted: widget.onSubmitted,
    decoration: InputDecoration(
      errorText: widget.erro,
      hintText: widget.dica,
      suffixIcon: IconButton(
        tooltip: esconder
            ? context.l10n.mostrarSenha
            : context.l10n.ocultarSenha,
        onPressed: () => setState(() => esconder = !esconder),
        icon: Icone(
          esconder ? 'olho' : 'olho_fechado',
          tamanho: 22,
          cor: Cores.cinza,
        ),
      ),
    ),
  );
}
