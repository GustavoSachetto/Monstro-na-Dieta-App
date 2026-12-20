import '../../../features/foto/domain/entity/foto.dart';
import '../l10n/l10n.dart';

/// Um passo da captura: para que serve a foto, o desenho da instrução, a guia
/// tracejada e, se for opcional, o texto para pular.
class Passo {
  const Passo(
    this.grupo,
    this.pose,
    this.mira,
    this.titulo,
    this.mini,
    this.texto, [
    this.pular,
  ]);

  final FinalidadeFoto grupo;
  final String pose, mira, titulo, mini, texto;
  final String? pular;
}

enum Roteiro { recipiente, colher, alimento, prato, maquina }

const _capa = FinalidadeFoto.capa;
const _trena = FinalidadeFoto.trena;

Map<Roteiro, List<Passo>> get roteiros => {
  Roteiro.recipiente: [
    Passo(
      _capa,
      'frente',
      'frente',
      textos.fotoDeFrente,
      textos.recipienteFrenteMini,
      textos.recipienteFrente,
    ),
    Passo(
      _capa,
      'diagonal',
      'diagonal',
      textos.fotoNaDiagonal,
      textos.recipienteDiagonalMini,
      textos.recipienteDiagonal,
      textos.pularFoto,
    ),
    Passo(
      _trena,
      'cima',
      'cima',
      textos.deCimaComTrena,
      textos.recipienteCimaMini,
      textos.recipienteCima,
    ),
    Passo(
      _trena,
      'lado',
      'lado',
      textos.deLadoTrenaEmPe,
      textos.baseNaMesa,
      textos.recipienteLado,
    ),
    Passo(
      FinalidadeFoto.balanca,
      'balanca',
      'balanca',
      textos.recipienteBalancaTitulo,
      textos.numeroNoTracejado,
      textos.recipienteBalanca,
    ),
  ],
  Roteiro.colher: [
    Passo(
      _capa,
      'frente',
      'colher',
      textos.fotoDeFrente,
      textos.colherFrenteMini,
      textos.colherFrente,
    ),
    Passo(
      _capa,
      'diagonal',
      'colherDiagonal',
      textos.fotoNaDiagonal,
      textos.colherDiagonalMini,
      textos.colherDiagonal,
      textos.pularFoto,
    ),
    Passo(
      _trena,
      'cima',
      'colherCima',
      textos.deCimaComTrena,
      textos.colherCimaMini,
      textos.colherCima,
    ),
    Passo(
      _trena,
      'lado',
      'colherLado',
      textos.deLadoTrenaEmPe,
      textos.colherLadoMini,
      textos.colherLado,
    ),
    Passo(
      FinalidadeFoto.balanca,
      'balanca',
      'balanca',
      textos.colherBalancaTitulo,
      textos.numeroNoTracejado,
      textos.colherBalanca,
    ),
  ],
  Roteiro.alimento: [
    Passo(
      _capa,
      'frente',
      'frente',
      textos.alimentoFotoTitulo,
      textos.alimentoFotoMini,
      textos.alimentoFoto,
      textos.pularFoto,
    ),
    Passo(
      FinalidadeFoto.rotulo,
      'rotulo',
      'rotulo',
      textos.tabelaNutricional,
      textos.tabelaMini,
      textos.tabelaTexto,
      textos.naoTemRotulo,
    ),
    Passo(
      _trena,
      'cima',
      'cima',
      textos.deCimaComTrena,
      textos.porcaoCimaMini,
      textos.porcaoCima,
      textos.naoPrecisoMedir,
    ),
    Passo(
      _trena,
      'lado',
      'lado',
      textos.deLadoTrenaEmPe,
      textos.baseNaMesa,
      textos.porcaoLado,
      textos.naoPrecisoMedir,
    ),
  ],
  Roteiro.prato: [
    Passo(
      FinalidadeFoto.prato,
      'prato',
      'prato',
      textos.pratoTitulo,
      textos.pratoMini,
      textos.pratoTexto,
    ),
  ],
  Roteiro.maquina: [
    Passo(
      _capa,
      'frente',
      'maquina',
      textos.maquinaTitulo,
      textos.maquinaMini,
      textos.maquinaTexto,
    ),
  ],
};
