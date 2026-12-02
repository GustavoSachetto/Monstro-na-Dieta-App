import 'dart:typed_data';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/foto.dart';
import '../theme/app_theme.dart';
import 'comuns.dart';
import '../utils/texto.dart';
import '../l10n/l10n.dart';

/// Uma imagem do app: foto gravada (bytes) ou desenho de exemplo (asset).
class Imagem {
  const Imagem.bytes(Uint8List this.bytes) : asset = null;
  const Imagem.asset(String this.asset) : bytes = null;

  final Uint8List? bytes;
  final String? asset;

  Widget widget({BoxFit ajuste = BoxFit.cover}) => bytes != null
      ? Image.memory(bytes!, fit: ajuste, gaplessPlayback: true)
      : SvgPicture.asset(asset!, fit: ajuste);
}

const _exemplos = {
  'pao_frances',
  'pao_de_forma',
  'leite_integral',
  'feijao_carioca',
  'pasta_de_amendoim',
  'macarrao_cozido',
  'molho_de_tomate',
  'whey_protein',
  'arroz_cozido',
  'aveia',
  'azeite',
  'banana',
  'batata_doce_cozida',
  'brocolis',
  'colher_de_cha',
  'colher_de_sobremesa',
  'colher_de_sopa',
  'colher_medidora',
  'concha',
  'copo_medidor',
  'feijao_cozido',
  'iogurte_natural',
  'leite_desnatado',
  'maca',
  'marmita_com_divisorias',
  'marmita_de_vidro',
  'ovo_cozido',
  'pao_integral',
  'patinho_moido',
  'peito_de_frango',
  'pote_pequeno',
  'tigela',
};
const _maquinas = {
  'cadeira_adutora',
  'cadeira_abdutora',
  'cadeira_flexora',
  'panturrilha_sentada',
  'abdominal_maquina',
  'agachamento',
  'banco_scott',
  'cadeira_extensora',
  'desenvolvimento',
  'leg_press',
  'mesa_flexora',
  'peck_deck',
  'puxada_na_frente',
  'remada_baixa',
  'rosca_direta',
  'supino_maquina',
  'supino_reto',
  'triceps_na_polia',
};

/// Fotos do item; sem nenhuma, o desenho de exemplo com o mesmo nome.
/// Nomes que usam o desenho de um alimento parecido.
const _parecidos = {
  'puxador_frente': 'puxada_na_frente',
  'leg_press_45': 'leg_press',
  'ovo_inteiro': 'ovo_cozido',
  'arroz_branco_cozido': 'arroz_cozido',
  'file_de_frango_grelhado': 'peito_de_frango',
  'azeite_de_oliva': 'azeite',
  'aveia_em_flocos': 'aveia',
};

List<Imagem> imagensDe(List<Foto> fotos, String nome, {bool maquina = false}) {
  final gravadas = [
    for (final f in fotos)
      if (f.dados != null) Imagem.bytes(f.dados!),
  ];
  if (gravadas.isNotEmpty) return gravadas;
  final s = _parecidos[slug(nome)] ?? slug(nome);
  if (maquina && _maquinas.contains(s)) {
    return [Imagem.asset('assets/images/maquinas/$s.svg')];
  }
  if (!maquina && _exemplos.contains(s)) {
    return [Imagem.asset('assets/images/exemplos/$s.svg')];
  }
  return const [];
}

/// Uma imagem em destaque; ao tocar, abre todas em tela cheia.
class ImagemPrincipal extends StatelessWidget {
  const ImagemPrincipal(this.imagens, {super.key});
  final List<Imagem> imagens;

  @override
  Widget build(BuildContext context) => imagens.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => abrirVisor(context, imagens),
              child: Avatar(
                imagem: imagens.first,
                reserva: const SizedBox.shrink(),
                tamanho: 96,
              ),
            ),
          ),
        );
}

/// Miniaturas; ao tocar, abre em tela cheia.
class Miniaturas extends StatelessWidget {
  const Miniaturas(this.imagens, {super.key, this.tamanho = 56});
  final List<Imagem> imagens;
  final double tamanho;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final (i, imagem) in imagens.indexed)
        GestureDetector(
          onTap: () => abrirVisor(context, imagens, i),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox.square(dimension: tamanho, child: imagem.widget()),
          ),
        ),
    ],
  );
}

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    this.imagem,
    required this.reserva,
    this.tamanho = 46,
  });
  final Imagem? imagem;
  final Widget reserva;
  final double tamanho;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: Container(
      width: tamanho,
      height: tamanho,
      color: Cores.verdeClaro,
      alignment: Alignment.center,
      child: imagem == null
          ? reserva
          : SizedBox(width: tamanho, height: tamanho, child: imagem!.widget()),
    ),
  );
}

void abrirVisor(BuildContext context, List<Imagem> imagens, [int inicial = 0]) {
  Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => _Visor(imagens, inicial)));
}

class _Visor extends StatefulWidget {
  const _Visor(this.imagens, this.inicial);
  final List<Imagem> imagens;
  final int inicial;

  @override
  State<_Visor> createState() => _VisorState();
}

class _VisorState extends State<_Visor> {
  late int n = widget.inicial;

  void _passar(int passo) =>
      setState(() => n = (n + passo) % widget.imagens.length);

  @override
  Widget build(BuildContext context) {
    final varias = widget.imagens.length > 1;
    return Scaffold(
      backgroundColor: const Color(0xFF0B120E),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // o mesmo Voltar, no mesmo lugar das outras telas
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Align(
                alignment: Alignment.centerRight,
                child: Botao.claro(
                  context.l10n.voltar,
                  icone: 'voltar',
                  compacto: true,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: widget.imagens[n].widget(ajuste: BoxFit.contain),
                  ),
                ),
              ),
            ),
            if (varias)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => _passar(-1),
                      icon: const Text(
                        '‹',
                        style: TextStyle(color: Colors.white, fontSize: 30),
                      ),
                    ),
                    Text(
                      context.l10n.contagemDe(n + 1, widget.imagens.length),
                      style: const TextStyle(color: Colors.white),
                    ),
                    IconButton(
                      onPressed: () => _passar(1),
                      icon: const Text(
                        '›',
                        style: TextStyle(color: Colors.white, fontSize: 30),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
