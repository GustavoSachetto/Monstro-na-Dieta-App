import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/foto.dart';
import '../theme/app_theme.dart';
import '../widgets/carregando.dart';
import '../widgets/comuns.dart';
import 'mira_painter.dart';
import 'roteiros.dart';
import '../l10n/l10n.dart';

typedef FotosCapturadas = Map<FinalidadeFoto, List<Uint8List>>;

/// Abre o passo a passo. Devolve `null` se o usuário fechar antes do fim, e um
/// mapa vazio se preferir o cadastro sem foto.
Future<FotosCapturadas?> capturar(BuildContext context, Roteiro roteiro) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<FotosCapturadas>(
        fullscreenDialog: true,
        builder: (_) => _CapturaPage(roteiro),
      ),
    );

enum _Modo { instrucao, camera, revisao }

class _CapturaPage extends StatefulWidget {
  const _CapturaPage(this.roteiro);
  final Roteiro roteiro;

  @override
  State<_CapturaPage> createState() => _CapturaPageState();
}

class _CapturaPageState extends State<_CapturaPage> {
  late final List<Passo> passos = roteiros[widget.roteiro]!;
  late final List<Uint8List?> tiradas = List.filled(passos.length, null);
  var indice = 0;
  var modo = _Modo.instrucao;
  CameraController? camera;
  Uint8List? foto;
  String? aviso;

  /// Muda a cada abertura ou fechamento, para descartar o que chegar atrasado.
  var _sessao = 0;

  Passo get passo => passos[indice];

  void _desligar() {
    _sessao++;
    camera?.dispose();
    camera = null;
  }

  @override
  void dispose() {
    _desligar();
    super.dispose();
  }

  void _instrucao([String? mensagem]) => setState(() {
    _desligar();
    modo = _Modo.instrucao;
    aviso = mensagem;
  });

  Future<void> _ligarCamera() async {
    _desligar();
    final sessao = _sessao;
    setState(() => modo = _Modo.camera);
    try {
      final cameras = await availableCameras();
      final traseira = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final nova = CameraController(
        traseira,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await nova.initialize();
      if (!mounted || sessao != _sessao) {
        await nova.dispose();
        return;
      }
      setState(() => camera = nova);
    } catch (_) {
      if (mounted && sessao == _sessao) {
        _instrucao(textos.naoAbriuCamera);
      }
    }
  }

  Future<void> _fotografar() async {
    final atual = camera;
    if (atual == null || atual.value.isTakingPicture) return;
    final sessao = _sessao;
    final bytes = await (await atual.takePicture()).readAsBytes();
    if (!mounted || sessao != _sessao) return;
    setState(() {
      _desligar();
      foto = bytes;
      modo = _Modo.revisao;
    });
  }

  Future<void> _galeria() async {
    final arquivo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      imageQuality: 70,
    );
    if (arquivo == null) return;
    final bytes = await arquivo.readAsBytes();
    if (mounted) _avancar(bytes);
  }

  void _avancar(Uint8List? bytes) {
    tiradas[indice] = bytes;
    if (indice < passos.length - 1) {
      indice++;
      _instrucao();
      return;
    }
    final saida = <FinalidadeFoto, List<Uint8List>>{};
    for (final (i, b) in tiradas.indexed) {
      if (b != null) saida.putIfAbsent(passos[i].grupo, () => []).add(b);
    }
    Navigator.of(context).pop(saida);
  }

  void _voltar() {
    if (modo == _Modo.instrucao && indice > 0) indice--;
    _instrucao();
  }

  @override
  Widget build(BuildContext context) {
    final escuro = modo != _Modo.instrucao;
    final cor = escuro ? Colors.white : Cores.texto;
    return Scaffold(
      backgroundColor: escuro ? Colors.black : Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: (escuro || indice > 0)
                            ? TextButton(
                                onPressed: _voltar,
                                child: Text(
                                  context.l10n.voltar,
                                  style: TextStyle(color: cor),
                                ),
                              )
                            : null,
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < passos.length; i++)
                              Container(
                                width: 16,
                                height: 4,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                color: cor.withValues(
                                  alpha: i <= indice ? 1 : .25,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            context.l10n.fechar,
                            style: TextStyle(color: cor),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: escuro ? _visor() : _explicacao()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _explicacao() => LayoutBuilder(
    builder: (context, limites) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: limites.maxHeight - 20),
        child: IntrinsicHeight(
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Cores.verdeClaro,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AspectRatio(
                  aspectRatio: 240 / 170,
                  child: SvgPicture.asset(
                    'assets/images/guia/${widget.roteiro.name}_${passo.pose}.svg',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                context.l10n.passoDe(indice + 1, passos.length),
                style: estiloSub,
              ),
              const SizedBox(height: 10),
              Text(
                passo.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                passo.texto,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Cores.cinza, height: 1.5),
              ),
              const Spacer(),
              if (aviso != null) Aviso(aviso!),
              Botao(context.l10n.vamosLa, icone: 'camera', onTap: _ligarCamera),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _galeria,
                    child: Text(context.l10n.usarDaGaleria),
                  ),
                  if (passo.pular != null)
                    TextButton(
                      onPressed: () => _avancar(null),
                      child: Text(passo.pular!),
                    ),
                ],
              ),
              // nos cadastros, dá para ir direto ao formulário
              if (widget.roteiro != Roteiro.prato)
                TextButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(<FinalidadeFoto, List<Uint8List>>{}),
                  child: Text(
                    context.l10n.cadastrarSemFoto,
                    style: const TextStyle(
                      color: Cores.cinza,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _visor() {
    final revisando = modo == _Modo.revisao;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            revisando ? context.l10n.ficouBoa : passo.mini,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        Expanded(
          child: Center(
            child: revisando
                ? Image.memory(foto!, fit: BoxFit.contain)
                : camera == null
                ? const Carregando(trilho: Colors.white24)
                : CameraPreview(
                    camera!,
                    child: CustomPaint(painter: MiraPainter(passo.mira)),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: revisando
              ? Row(
                  children: [
                    Expanded(
                      child: Botao.claro(
                        context.l10n.tirarOutra,
                        onTap: _ligarCamera,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Botao(
                        context.l10n.usarFoto,
                        onTap: () => _avancar(foto),
                      ),
                    ),
                  ],
                )
              : Semantics(
                  label: context.l10n.tirarFoto,
                  button: true,
                  child: GestureDetector(
                    onTap: _fotografar,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(
                          alpha: camera == null ? .35 : 1,
                        ),
                        border: Border.all(color: Colors.grey, width: 5),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
