import '../domain/foto.dart';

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

const roteiros = <Roteiro, List<Passo>>{
  Roteiro.recipiente: [
    Passo(
      _capa,
      'frente',
      'frente',
      'Foto de frente',
      'Centralize o recipiente no tracejado',
      'Esta é uma foto de representação do recipiente, para você identificá-lo depois. Fotografe de frente.',
    ),
    Passo(
      _capa,
      'diagonal',
      'diagonal',
      'Foto na diagonal',
      'Encaixe o recipiente no tracejado',
      'Ainda para identificação: incline o celular e mostre o recipiente na diagonal, se possível.',
      'Pular esta foto',
    ),
    Passo(
      _trena,
      'cima',
      'cima',
      'De cima, com a trena',
      'Recipiente no centro, trena junto à borda',
      'Agora é para medir. Coloque a trena ao lado do recipiente e fotografe de cima, com os números legíveis.',
    ),
    Passo(
      _trena,
      'lado',
      'lado',
      'De lado, com a trena em pé',
      'Base na mesa, trena em pé ao lado',
      'Deixe a trena em pé ao lado do recipiente e fotografe na altura dele, para a IA medir a altura.',
    ),
    Passo(
      FinalidadeFoto.balanca,
      'balanca',
      'balanca',
      'Cheio de água, na balança',
      'Número do visor dentro do tracejado',
      'Zere a balança com o recipiente vazio, encha de água e fotografe o visor mostrando o peso.',
    ),
  ],
  Roteiro.colher: [
    Passo(
      _capa,
      'frente',
      'colher',
      'Foto de frente',
      'Centralize a colher no tracejado',
      'Esta é uma foto de representação da colher, para você identificá-la depois.',
    ),
    Passo(
      _capa,
      'diagonal',
      'colherDiagonal',
      'Foto na diagonal',
      'Encaixe a colher no tracejado',
      'Ainda para identificação: incline o celular e mostre a colher na diagonal, se possível.',
      'Pular esta foto',
    ),
    Passo(
      _trena,
      'cima',
      'colherCima',
      'De cima, com a trena',
      'Trena ao lado, do cabo à ponta',
      'Agora é para medir. Coloque a trena ao lado da colher e fotografe de cima, com os números legíveis.',
    ),
    Passo(
      _trena,
      'lado',
      'colherLado',
      'De lado, com a trena em pé',
      'Colher na mesa, trena em pé ao lado',
      'Deixe a trena em pé ao lado da colher e fotografe na altura dela, para a IA medir a profundidade.',
    ),
    Passo(
      FinalidadeFoto.balanca,
      'balanca',
      'balanca',
      'Cheia de água, na balança',
      'Número do visor dentro do tracejado',
      'Zere a balança com a colher vazia, encha de água até a borda e fotografe o visor.',
    ),
  ],
  Roteiro.alimento: [
    Passo(
      _capa,
      'frente',
      'frente',
      'Foto do alimento',
      'Centralize o alimento no tracejado',
      'Foto de representação, para você identificar o alimento na lista.',
      'Pular esta foto',
    ),
    Passo(
      FinalidadeFoto.rotulo,
      'rotulo',
      'rotulo',
      'Tabela nutricional',
      'Tabela inteira dentro do tracejado',
      'Fotografe a tabela nutricional de frente, sem reflexos, para a IA preencher os valores.',
      'Não tem rótulo',
    ),
    Passo(
      _trena,
      'cima',
      'cima',
      'De cima, com a trena',
      'Alimento no centro, trena junto à borda',
      'Coloque a porção de referência com a trena ao lado e fotografe de cima.',
      'Não preciso medir',
    ),
    Passo(
      _trena,
      'lado',
      'lado',
      'De lado, com a trena em pé',
      'Base na mesa, trena em pé ao lado',
      'Deixe a trena em pé ao lado da porção e fotografe na altura dela.',
      'Não preciso medir',
    ),
  ],
  Roteiro.prato: [
    Passo(
      FinalidadeFoto.prato,
      'prato',
      'prato',
      'Seu prato e sua mão',
      'Prato no círculo, mão aberta ao lado',
      'Fotografe o prato de cima, com a sua mão aberta ao lado, na mesma altura. Ela serve de referência de tamanho.',
    ),
  ],
  Roteiro.maquina: [
    Passo(
      _capa,
      'frente',
      'maquina',
      'Foto da máquina',
      'A máquina inteira dentro do tracejado',
      'Fotografe a máquina inteira, de frente ou na diagonal, para ela entrar no catálogo da sua academia.',
    ),
  ],
};
