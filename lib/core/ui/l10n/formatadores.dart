import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../utils/datas.dart';
import 'l10n.dart';

/// O formato segue o idioma em uso.
DateFormat _formato(DateFormat Function(String idioma) criar) {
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

/// Número sem casas sobrando, com o separador decimal do idioma.
String numero(num valor, [int casas = 1]) {
  final texto = valor.toStringAsFixed(casas);
  final limpo = texto.contains('.')
      ? texto.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '')
      : texto;
  return textos.localeName == 'pt' ? limpo.replaceAll('.', ',') : limpo;
}

String nomeDoGrupo(String grupo) => switch (grupo) {
  'Peito' => textos.grupoPeito,
  'Costas' => textos.grupoCostas,
  'Pernas' => textos.grupoPernas,
  'Ombro' => textos.grupoOmbro,
  'Bíceps' => textos.grupoBiceps,
  'Tríceps' => textos.grupoTriceps,
  'Abdômen' => textos.grupoAbdomen,
  _ => grupo,
};
