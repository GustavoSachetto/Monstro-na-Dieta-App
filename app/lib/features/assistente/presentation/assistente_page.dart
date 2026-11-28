import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/ia_config.dart';
import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/icone.dart';
import '../../../core/widgets/imagens.dart';
import '../domain/acao_proposta.dart';
import '../domain/mensagem_chat.dart';
import '../domain/prompts.dart';
import 'assistente_controller.dart';

class AssistentePage extends StatefulWidget {
  const AssistentePage({super.key});

  @override
  State<AssistentePage> createState() => _AssistentePageState();
}

class _AssistentePageState extends State<AssistentePage> {
  final campo = TextEditingController();

  /// Fotos escolhidas, aguardando envio.
  final anexos = <Uint8List>[];

  /// Segundos da gravação em andamento; nulo = não está gravando.
  int? gravando;
  Timer? _relogio;

  @override
  void dispose() {
    _relogio?.cancel();
    campo.dispose();
    super.dispose();
  }

  String _duracao(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  void _gravar() {
    setState(() => gravando = 0);
    _relogio = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => gravando = gravando! + 1),
    );
  }

  void _encerrar({required bool enviar}) {
    final segundos = gravando!;
    _relogio?.cancel();
    setState(() => gravando = null);
    if (enviar) Deps.of(context).assistente.enviarAudio(segundos);
  }

  void _enviar(String texto) {
    final c = Deps.of(context).assistente;
    if (c.digitando) return; // não perde o que foi digitado
    final fotos = [...anexos];
    campo.clear();
    setState(anexos.clear);
    c.enviar(texto, fotos: fotos);
  }

  void _aviso(String texto) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _anexar() async {
    const limite = IaConfig.fotosPorMensagem;
    if (anexos.length >= limite) {
      return _aviso('Dá para mandar até $limite fotos de cada vez.');
    }
    final origem = await abrirFolha<ImageSource>(
      context,
      'Enviar fotos',
      (folha) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao(
            'Tirar foto',
            icone: 'camera',
            onTap: () => Navigator.of(folha).pop(ImageSource.camera),
          ),
          const SizedBox(height: 8),
          Botao.claro(
            'Escolher da galeria',
            onTap: () => Navigator.of(folha).pop(ImageSource.gallery),
          ),
        ],
      ),
    );
    if (origem == null) return;
    try {
      // reduzidas: basta para ler rótulo e não pesam no envio
      final picker = ImagePicker();
      final livres = limite - anexos.length;
      // da galeria vêm várias; a câmera tira uma por toque
      final arquivos = origem == ImageSource.gallery && livres > 1
          ? await picker.pickMultiImage(
              maxWidth: 1280,
              maxHeight: 1280,
              imageQuality: 75,
              limit: livres,
            )
          : [
              ?await picker.pickImage(
                source: origem,
                maxWidth: 1280,
                maxHeight: 1280,
                imageQuality: 75,
              ),
            ];
      // nem toda plataforma respeita o limite do seletor
      final bytes = [
        for (final a in arquivos.take(livres)) await a.readAsBytes(),
      ];
      if (!mounted) return;
      setState(() => anexos.addAll(bytes));
      if (arquivos.length > livres) _aviso('Fiquei com as $limite primeiras.');
    } catch (_) {
      if (mounted) _aviso('Não consegui abrir a foto.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = Deps.of(context);
    final c = deps.assistente;
    return ListenableBuilder(
      listenable: Listenable.merge([c, deps.refeicoes]),
      builder: (context, _) => Material(
        color: Colors.white,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Tonhão',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Botao.claro(
                      'Voltar',
                      icone: 'voltar',
                      compacto: true,
                      onTap: c.fechar,
                    ),
                  ],
                ),
              ),
              _palco(c, deps.refeicoes.xpTotal),
              Expanded(
                // de baixo para cima: a conversa já abre no fim
                child: ListView(
                  reverse: true,
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (c.digitando)
                      _balao(Autor.assistente, const Text('...')),
                    for (final m in c.mensagens.reversed) _mensagem(c, m),
                  ],
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final s in Prompts.sugestoes)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(s),
                          onPressed: () => _enviar(s),
                        ),
                      ),
                  ],
                ),
              ),
              _entrada(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _palco(AssistenteController c, int xpTotal) {
    final fala = switch (c.pose) {
      PoseTonhao.pensa => 'Hmm, deixa eu ver...',
      PoseTonhao.flex => 'ISSO, MONSTRO!',
      PoseTonhao.normal => 'Bora treinar a dieta!',
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFB13D), Color(0xFFE5533D)],
        ),
      ),
      child: Row(
        children: [
          AnimatedScale(
            scale: c.pose == PoseTonhao.flex ? 1.08 : 1,
            alignment: Alignment.bottomCenter,
            duration: const Duration(milliseconds: 300),
            child: SvgPicture.asset(
              'assets/images/tonhao/${c.pose.name}.svg',
              width: 120,
              height: 124,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nível ${xpTotal ~/ 100 + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
                Text(
                  fala,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: (xpTotal % 100) / 100,
                  minHeight: 9,
                  color: const Color(0xFFFFF27A),
                  backgroundColor: Colors.black26,
                  borderRadius: BorderRadius.circular(9),
                ),
                Text(
                  '${xpTotal % 100}/100 XP · +10 por refeição concluída',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Uma foto grande ou uma grade; ao tocar, abre todas em tela cheia.
  Widget _fotos(List<Uint8List> fotos) {
    final lado = fotos.length == 1 ? 200.0 : 96.0;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (i, foto) in fotos.indexed)
          GestureDetector(
            onTap: () => abrirVisor(context, [
              for (final f in fotos) Imagem.bytes(f),
            ], i),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                foto,
                width: lado,
                height: lado,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            ),
          ),
      ],
    );
  }

  Widget _balao(Autor autor, Widget conteudo) => Align(
    alignment: autor == Autor.usuario
        ? Alignment.centerRight
        : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      constraints: const BoxConstraints(maxWidth: 300),
      decoration: BoxDecoration(
        color: autor == Autor.usuario ? Cores.verde : Cores.campo,
        borderRadius: BorderRadius.circular(18),
      ),
      child: conteudo,
    ),
  );

  Widget _mensagem(AssistenteController c, MensagemChat m) {
    final doUsuario = m.autor == Autor.usuario;
    final cor = doUsuario ? Colors.white : Cores.texto;
    final acao = m.acao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _balao(
          m.autor,
          m.fotos.isNotEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _fotos(m.fotos),
                    if (m.conteudo.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(m.conteudo, style: TextStyle(color: cor)),
                      ),
                  ],
                )
              : m.tipo == TipoMensagem.audio
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icone('tocar', cor: cor),
                    const SizedBox(width: 8),
                    Text(
                      '▮▯▮▮▯▮▯▮  ${_duracao(m.duracaoSeg ?? 1)}',
                      style: TextStyle(color: cor),
                    ),
                  ],
                )
              : Text(m.conteudo, style: TextStyle(color: cor, height: 1.4)),
        ),
        if (acao != null) _acao(c, acao),
      ],
    );
  }

  Widget _acao(AssistenteController c, AcaoProposta a) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      width: 280,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7EF),
        border: Border.all(color: const Color(0xFFFFCFA3), width: 1.5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AÇÃO PROPOSTA',
            style: TextStyle(
              color: Cores.laranjaEscuro,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(a.titulo, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(a.detalhe, style: const TextStyle(fontSize: 13)),
          InkWell(
            onTap: () => _detalhes(a),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Ver detalhes',
                style: TextStyle(
                  color: Cores.laranjaEscuro,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
          switch (a.status) {
            StatusAcao.pendente => Row(
              children: [
                Expanded(
                  child: Botao(
                    'Aplicar',
                    cor: Cores.laranja,
                    compacto: true,
                    onTap: () => c.responderAcao(a, StatusAcao.aplicada),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Botao(
                    'Cancelar',
                    cor: const Color(0xFFFFE8D4),
                    corTexto: Cores.laranjaEscuro,
                    compacto: true,
                    onTap: () => c.responderAcao(a, StatusAcao.cancelada),
                  ),
                ),
              ],
            ),
            StatusAcao.aplicada => Row(
              children: [
                const Expanded(
                  child: Text(
                    'Aplicado',
                    style: TextStyle(
                      color: Cores.verde,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (c.podeDesfazer(a))
                  Botao(
                    'Voltar atrás',
                    icone: 'voltar',
                    cor: const Color(0xFFFFE8D4),
                    corTexto: Cores.laranjaEscuro,
                    compacto: true,
                    onTap: () => c.desfazerAcao(a),
                  ),
              ],
            ),
            StatusAcao.desfeita => const Text(
              'Desfeito',
              style: TextStyle(color: Cores.cinza, fontWeight: FontWeight.w700),
            ),
            StatusAcao.falhou => const Text(
              'Não aplicado',
              style: TextStyle(
                color: Cores.vermelho,
                fontWeight: FontWeight.w700,
              ),
            ),
            StatusAcao.cancelada => const Text(
              'Cancelado',
              style: TextStyle(color: Cores.cinza, fontWeight: FontWeight.w700),
            ),
          },
        ],
      ),
    ),
  );

  /// Lista cada mudança que o cartão vai fazer (ou fez).
  Future<void> _detalhes(AcaoProposta a) => abrirFolha<void>(
    context,
    'Detalhes da proposta',
    (_) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in a.itens.indexed)
          Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${i + 1}. ${item.titulo}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(item.detalhe, style: estiloSub),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _previa() => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (i, foto) in anexos.indexed)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  foto,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Semantics(
                  label: 'Remover foto ${i + 1}',
                  button: true,
                  child: GestureDetector(
                    onTap: () => setState(() => anexos.removeAt(i)),
                    child: const CircleAvatar(
                      radius: 11,
                      backgroundColor: Colors.black54,
                      child: Text('×', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
  );

  Widget _entrada() {
    IconButton botao(
      String icone,
      String dica,
      VoidCallback onTap, [
      bool perigo = false,
    ]) => IconButton.filled(
      tooltip: dica,
      style: IconButton.styleFrom(
        backgroundColor: perigo ? const Color(0xFFFDECEB) : Cores.verde,
        minimumSize: const Size(48, 48),
      ),
      onPressed: onTap,
      icon: Icone(icone, cor: perigo ? Cores.vermelho : Colors.white),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: gravando != null
          ? Row(
              children: [
                botao(
                  'lixo',
                  'Descartar áudio',
                  () => _encerrar(enviar: false),
                  true,
                ),
                Expanded(
                  child: Text(
                    '●  ${_duracao(gravando!)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Cores.laranjaEscuro,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                botao('enviar', 'Enviar áudio', () => _encerrar(enviar: true)),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (anexos.isNotEmpty) _previa(),
                Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Enviar foto',
                      style: IconButton.styleFrom(
                        backgroundColor: Cores.verdeClaro,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _anexar,
                      icon: const Icone('camera', cor: Cores.verde),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: campo,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _enviar,
                        decoration: InputDecoration(
                          hintText: anexos.isEmpty
                              ? 'Escreva sua mensagem'
                              : 'Legenda (opcional)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // sem texto nem foto, o microfone; senão, o enviar
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: campo,
                      builder: (_, valor, _) =>
                          valor.text.isEmpty && anexos.isEmpty
                          ? botao('microfone', 'Gravar áudio', _gravar)
                          : botao(
                              'enviar',
                              'Enviar',
                              () => _enviar(campo.text),
                            ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
