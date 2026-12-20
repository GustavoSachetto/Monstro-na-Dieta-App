import '../../../alimentos/domain/entity/alimento.dart';
import '../../../utensilios/domain/entity/utensilio.dart';

/// Quantas colheres rasas, arredondando para meias.
double colheresRasas(Alimento alimento, double quantidade, Utensilio colher) =>
    (quantidade * alimento.mlPorUnidade / colher.capacidadeMl * 2).round() / 2;

/// As colheres escritas: "2", "½" ou "1 ½".
String emColheres(
  Alimento alimento,
  double quantidade,
  Utensilio colher, {
  String menosDeMeia = 'menos de meia',
}) {
  final n = colheresRasas(alimento, quantidade, colher);
  if (n == 0) return menosDeMeia;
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
