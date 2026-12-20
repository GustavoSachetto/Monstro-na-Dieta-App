const _acentos = 'áàâãäéèêëíìîïóòôõöúùûüç';
const _simples = 'aaaaaeeeeiiiiooooouuuuc';

String semAcento(String texto) {
  var saida = texto.toLowerCase();
  for (var i = 0; i < _acentos.length; i++) {
    saida = saida.replaceAll(_acentos[i], _simples[i]);
  }
  return saida;
}

/// Nome de arquivo a partir de um nome: "Pão integral" -> "pao_integral".
String slug(String texto) =>
    semAcento(texto.trim())
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');

double? lerNumero(String texto) =>
    double.tryParse(texto.trim().replaceAll(',', '.'));
