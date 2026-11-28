/// Datas do app são guardadas como texto `AAAA-MM-DD`.
String chaveDia(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String chaveHoje() => chaveDia(DateTime.now());

DateTime lerData(String chave) => DateTime.parse('${chave}T12:00:00');

const nomesMeses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', //
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

String porExtenso(String chave) {
  final d = lerData(chave);
  return '${d.day} de ${nomesMeses[d.month - 1]} de ${d.year}';
}

int idadeEm(DateTime nascimento, [DateTime? hoje]) {
  final agora = hoje ?? DateTime.now();
  var idade = agora.year - nascimento.year;
  if (agora.month < nascimento.month ||
      (agora.month == nascimento.month && agora.day < nascimento.day)) {
    idade--;
  }
  return idade;
}
