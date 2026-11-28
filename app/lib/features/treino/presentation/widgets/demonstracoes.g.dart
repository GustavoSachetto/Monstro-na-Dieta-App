// Gerado a partir das animações da POC. Cada peça vai da posição inicial à final e volta.

sealed class Peca {
  const Peca(this.cor);
  final int cor;
}

class Linha extends Peca {
  const Linha(super.cor, this.largura, this.inicio, this.fim);
  final double largura;
  final String inicio;
  final String fim;
}

class Bola extends Peca {
  const Bola(super.cor, this.raio, this.x1, this.y1, this.x2, this.y2);
  final double raio, x1, y1, x2, y2;
}

const Map<String, List<Peca>> demonstracoes = {
  'supino reto': [
    Linha(0xFF4A5560, 6, 'M14 68H70', 'M14 68H70'),
    Linha(0xFF4A5560, 3, 'M22 68v20M62 68v20', 'M22 68v20M62 68v20'),
    Linha(0xFF34495E, 9, 'M56 59L72 62L76 85', 'M56 59L72 62L76 85'),
    Linha(0xFF23A06A, 13, 'M30 59H56', 'M30 59H56'),
    Bola(0xFFE9B48C, 8, 19, 57, 19, 57),
    Linha(0xFFE9B48C, 7, 'M34 57L34 42L34 28', 'M34 57L48 64L37 49'),
    Bola(0xFF4A5560, 8, 34, 28, 37, 49),
    Bola(0xFFC9D1D6, 2.5, 34, 28, 37, 49),
  ],
  'agachamento': [
    Linha(0xFF34495E, 10, 'M46 52L49 69L45 86', 'M35 65L59 67L47 86'),
    Linha(0xFF23A06A, 14, 'M48 30L46 52', 'M53 46L35 65'),
    Bola(0xFFE9B48C, 8.5, 50, 17, 62, 36),
    Bola(0xFF4A5560, 8, 43, 29, 48, 43),
    Bola(0xFFC9D1D6, 2.5, 43, 29, 48, 43),
    Linha(0xFFE9B48C, 6, 'M49 33L57 40L45 30', 'M54 49L62 55L50 44'),
  ],
  'puxada na frente': [
    Linha(0xFF4A5560, 2, 'M48 0V14', 'M48 0V40'),
    Linha(
      0xFF34495E,
      9,
      'M48 68L33 72V86M48 68L63 72V86',
      'M48 68L33 72V86M48 68L63 72V86',
    ),
    Linha(0xFF23A06A, 16, 'M48 51V66', 'M48 51V66'),
    Bola(0xFFE9B48C, 8.5, 48, 35, 48, 35),
    Linha(
      0xFFE9B48C,
      7,
      'M41 51L28 33L24 15M55 51L68 33L72 15',
      'M41 51L24 62L26 41M55 51L72 62L70 41',
    ),
    Linha(0xFF4A5560, 4, 'M16 15H80', 'M16 41H80'),
    Linha(0xFF4A5560, 5, 'M34 74H62M48 74V88', 'M34 74H62M48 74V88'),
  ],
  'rosca direta': [
    Linha(0xFF34495E, 10, 'M46 56L48 71V86', 'M46 56L48 71V86'),
    Linha(0xFF23A06A, 14, 'M46 32V55', 'M46 32V55'),
    Bola(0xFFE9B48C, 8.5, 47, 18, 47, 18),
    Linha(0xFFE9B48C, 8, 'M46 34L48 51L54 68', 'M46 34L48 51L62 36'),
    Bola(0xFF4A5560, 8, 54, 69, 63, 35),
    Bola(0xFFC9D1D6, 2.5, 54, 69, 63, 35),
  ],
  'abdominal': [
    Linha(0xFF34495E, 10, 'M50 80L66 60L79 83', 'M50 80L66 60L79 83'),
    Linha(0xFF23A06A, 14, 'M50 80L24 80', 'M50 80L34 57'),
    Bola(0xFFE9B48C, 8.5, 12, 78, 27, 43),
    Linha(0xFFE9B48C, 6, 'M27 76L36 68L47 72', 'M35 60L47 66L61 62'),
  ],
  'peck deck': [
    Linha(0xFF4A5560, 5, 'M34 74H62M48 74V88', 'M34 74H62M48 74V88'),
    Linha(
      0xFF34495E,
      9,
      'M48 70L33 74V87M48 70L63 74V87',
      'M48 70L33 74V87M48 70L63 74V87',
    ),
    Linha(0xFF23A06A, 17, 'M48 50V68', 'M48 50V68'),
    Bola(0xFFE9B48C, 8.5, 48, 33, 48, 33),
    Linha(
      0xFFE9B48C,
      7,
      'M40 50L18 50L16 30M56 50L78 50L80 30',
      'M40 50L30 60L45 40M56 50L66 60L51 40',
    ),
  ],
  'tríceps na polia': [
    Linha(0xFF4A5560, 2, 'M66 0L66 44', 'M66 0L58 68'),
    Linha(0xFF34495E, 10, 'M44 58L46 72V87', 'M44 58L46 72V87'),
    Linha(0xFF23A06A, 14, 'M42 34L44 56', 'M42 34L44 56'),
    Bola(0xFFE9B48C, 8.5, 44, 20, 44, 20),
    Linha(0xFFE9B48C, 8, 'M43 36L46 53L66 45', 'M43 36L46 53L58 69'),
    Linha(0xFF4A5560, 5, 'M62 45H71', 'M54 69H63'),
  ],
  'remada baixa': [
    Linha(
      0xFF4A5560,
      5,
      'M14 74H48M30 74V87M80 62V86',
      'M14 74H48M30 74V87M80 62V86',
    ),
    Linha(0xFF34495E, 9, 'M32 69L56 60L76 74', 'M32 69L56 60L76 74'),
    Linha(0xFF23A06A, 14, 'M32 66L40 44', 'M32 66L28 43'),
    Bola(0xFFE9B48C, 8.5, 45, 31, 27, 28),
    Linha(0xFFE9B48C, 7, 'M39 46L54 52L70 55', 'M29 46L18 58L39 55'),
    Linha(0xFF4A5560, 2, 'M70 55H96', 'M39 55H96'),
  ],
  'leg press': [
    Linha(0xFF4A5560, 6, 'M8 56L24 86H46', 'M8 56L24 86H46'),
    Linha(0xFF23A06A, 14, 'M18 54L34 76', 'M18 54L34 76'),
    Bola(0xFFE9B48C, 8.5, 13, 41, 13, 41),
    Linha(0xFF34495E, 10, 'M36 78L40 52L58 56', 'M36 78L54 62L72 42'),
    Linha(0xFF4A5560, 7, 'M52 42L68 68', 'M66 28L82 54'),
    Linha(0xFFE9B48C, 6, 'M21 58L30 66L38 76', 'M21 58L30 66L38 76'),
  ],
  'abdominal máquina': [
    Linha(0xFF4A5560, 5, 'M30 74H56M43 74V87', 'M30 74H56M43 74V87'),
    Linha(0xFF34495E, 9, 'M42 69L64 70V87', 'M42 69L64 70V87'),
    Linha(0xFF23A06A, 14, 'M42 66V44', 'M42 66L58 51'),
    Bola(0xFFE9B48C, 8.5, 42, 30, 71, 45),
    Linha(0xFFE9B48C, 6, 'M43 46L55 52L54 34', 'M58 52L66 66L72 53'),
    Linha(0xFF4A5560, 2, 'M54 34H96', 'M72 53L96 34'),
  ],
};
