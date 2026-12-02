import '../../alimentos/domain/alimento.dart';
import '../../utensilios/domain/utensilio.dart';
import '../../../core/l10n/l10n.dart';

/// Quantas colheres rasas, arredondando para meias.
String emColheres(Alimento alimento, double quantidade, Utensilio colher) {
  final n =
      (quantidade * alimento.mlPorUnidade / colher.capacidadeMl * 2).round() /
      2;
  if (n == 0) return textos.menosDeMeia;
  final inteiro = n.floor();
  if (n == inteiro) return '$inteiro';
  return inteiro == 0 ? '½' : '$inteiro ½';
}

/// Colheres utilizáveis, da maior para a menor.
List<Utensilio> colheresPorTamanho(Iterable<Utensilio> utensilios) =>
    utensilios
        .where((u) => u.tipo == TipoUtensilio.colher && u.capacidadeMl > 0)
        .toList()
      ..sort((a, b) => b.capacidadeMl.compareTo(a.capacidadeMl));
