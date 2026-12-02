import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// Datas do app são guardadas como texto `AAAA-MM-DD`.
String chaveDia(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String chaveHoje() => chaveDia(DateTime.now());

DateTime lerData(String chave) => DateTime.parse('${chave}T12:00:00');

/// O formato segue o idioma em uso.
DateFormat _formato(DateFormat Function(String idioma) criar) {
  // os dados vêm no pacote: ficam prontos na mesma chamada
  initializeDateFormatting();
  return criar(textos.localeName);
}

String _maiuscula(String t) => '${t[0].toUpperCase()}${t.substring(1)}';

/// "Janeiro" ou "January".
String nomeDoMes(int mes) =>
    _maiuscula(_formato(DateFormat.MMMM).format(DateTime(2000, mes)));

/// "Janeiro de 2026" ou "January 2026".
String mesEAno(DateTime d) => _maiuscula(_formato(DateFormat.yMMMM).format(d));

/// Inicial de cada dia da semana, começando no domingo.
List<String> iniciaisDaSemana() =>
    _formato(DateFormat.yMd).dateSymbols.STANDALONENARROWWEEKDAYS;

String porExtenso(String chave) =>
    _formato(DateFormat.yMMMMd).format(lerData(chave));

String horaDe(DateTime d) => _formato(DateFormat.jm).format(d);

/// Separador de dias de uma conversa: Hoje, Ontem ou a data.
String rotuloDoDia(DateTime d, [DateTime? hoje]) {
  final agora = hoje ?? DateTime.now();
  final chave = chaveDia(d);
  if (chave == chaveDia(agora)) return textos.hoje;
  if (chave == chaveDia(DateTime(agora.year, agora.month, agora.day - 1))) {
    return textos.ontem;
  }
  return d.year == agora.year
      ? _formato(DateFormat.MMMMd).format(d)
      : porExtenso(chave);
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
