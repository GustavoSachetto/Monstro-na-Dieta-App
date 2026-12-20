/// Pontos de partida por quantidade de treinos; cada grupo pode mudar de letra.
const modelosTreino = <String, Map<String, List<String>>>{
  'AB': {
    'A': ['Peito', 'Costas', 'Ombro', 'Bíceps', 'Tríceps'],
    'B': ['Pernas', 'Abdômen'],
  },
  'ABC': {
    'A': ['Peito', 'Ombro', 'Tríceps'],
    'B': ['Costas', 'Bíceps'],
    'C': ['Pernas', 'Abdômen'],
  },
  'ABCD': {
    'A': ['Peito', 'Tríceps'],
    'B': ['Costas', 'Bíceps'],
    'C': ['Pernas'],
    'D': ['Ombro', 'Abdômen'],
  },
  'ABCDE': {
    'A': ['Peito'],
    'B': ['Costas'],
    'C': ['Pernas'],
    'D': ['Ombro', 'Abdômen'],
    'E': ['Bíceps', 'Tríceps'],
  },
};

const gruposMusculares = [
  'Peito',
  'Costas',
  'Pernas',
  'Ombro',
  'Bíceps',
  'Tríceps',
  'Abdômen',
];

String repeticaoPadrao(String grupo) =>
    grupo == 'Abdômen' ? '3 x 20' : (grupo == 'Pernas' ? '4 x 12' : '3 x 12');

/// Nomes oferecidos ao fotografar uma máquina (nome, grupo).
const catalogoMaquinas = <(String, String)>[
  ('Supino máquina', 'Peito'),
  ('Desenvolvimento', 'Ombro'),
  ('Leg press', 'Pernas'),
  ('Cadeira extensora', 'Pernas'),
  ('Mesa flexora', 'Pernas'),
  ('Puxada na frente', 'Costas'),
  ('Remada baixa', 'Costas'),
  ('Tríceps na polia', 'Tríceps'),
  ('Banco Scott', 'Bíceps'),
  ('Abdominal máquina', 'Abdômen'),
  ('Peck deck', 'Peito'),
  ('Agachamento', 'Pernas'),
  ('Cadeira adutora', 'Pernas'),
  ('Cadeira abdutora', 'Pernas'),
  ('Cadeira flexora', 'Pernas'),
  ('Panturrilha sentada', 'Pernas'),
];

/// Treino concluído vai para o fim da fila; se algo for desmarcado, volta à frente.
List<String> rotacionarFila(
  List<String> fila,
  String letra, {
  required bool completo,
}) {
  final outras = fila.where((l) => l != letra).toList();
  return completo ? [...outras, letra] : [letra, ...outras];
}
