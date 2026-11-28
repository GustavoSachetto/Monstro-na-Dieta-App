import 'package:flutter/painting.dart';

/// Para onde o personagem olha: posição dos olhos a partir do centro da cabeça,
/// no começo e no fim do movimento. De frente são dois; de lado, um só.
class Olhar {
  const Olhar(this.inicio, [List<Offset>? fim]) : fim = fim ?? inicio;
  final List<Offset> inicio, fim;
}

const _frente = Olhar([Offset(-3, -1), Offset(3, -1)]);
const _direita = Olhar([Offset(4, -1.5)]);

/// Uma entrada para cada animação.
const olhares = <String, Olhar>{
  'supino reto': Olhar([Offset(1, -4)]),
  'supino inclinado com halteres': Olhar([Offset(2.5, -3.5)]),
  'agachamento': _direita,
  'puxada na frente': _frente,
  'puxador frente fechado': _frente,
  'rosca direta': _direita,
  'rosca alternada': _direita,
  'rosca concentrada': Olhar([Offset(4, 1)]),
  // deitado de costas no começo, sentado no fim
  'abdominal': Olhar([Offset(1, -4)], [Offset(4, -1.5)]),
  'abdominal máquina': _direita,
  'peck deck': _frente,
  'tríceps na polia': _direita,
  'remada baixa': _direita,
  'leg press': _direita,
  'elevação lateral halteres': _frente,
  'elevação frontal com halter alternada': _direita,
  'cadeira extensora': _direita,
  'cadeira flexora': _direita,
  'cadeira adutora (fechar)': _frente,
  'cadeira abdutora (abrir)': _frente,
  'panturrilha sentada (máquina)': _direita,
  // de bruços, com a cabeça à esquerda: olham para a frente e para baixo
  'mesa flexora': Olhar([Offset(-3.5, 2)]),
  'prancha': Olhar([Offset(-2.5, 3)]),
};
