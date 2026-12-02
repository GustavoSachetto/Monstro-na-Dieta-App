import '../../../core/utils/texto.dart';
import '../../../core/l10n/l10n.dart';

/// Problema que o modelo deve conhecer (e explicar ao usuário).
class ErroFerramenta implements Exception {
  const ErroFerramenta(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

typedef Argumentos = Map<String, Object?>;

/// Uma mudança pronta para o usuário confirmar.
class Mudanca {
  const Mudanca(this.titulo, this.detalhe, this.aplicar);

  final String titulo, detalhe;
  final Future<void> Function() aplicar;
}

sealed class Ferramenta {
  const Ferramenta(
    this.nome,
    this.descricao, {
    this.parametros = const {},
    this.obrigatorios = const [],
  });

  final String nome;
  final String descricao;
  final Map<String, Map<String, Object?>> parametros;
  final List<String> obrigatorios;

  Map<String, Object?> get declaracao => {
    'type': 'function',
    'name': nome,
    'description': descricao,
    'parameters': {
      'type': 'object',
      'properties': parametros,
      'required': obrigatorios,
    },
  };
}

/// Só lê: o resultado volta direto para o modelo.
class FerramentaConsulta extends Ferramenta {
  const FerramentaConsulta(
    super.nome,
    super.descricao, {
    required this.consultar,
    super.parametros,
    super.obrigatorios,
  });

  final Future<Object?> Function(Argumentos) consultar;
}

/// Escreve: valida e descreve a mudança; só grava se o usuário confirmar.
class FerramentaEscrita extends Ferramenta {
  const FerramentaEscrita(
    super.nome,
    super.descricao, {
    required this.preparar,
    super.parametros,
    super.obrigatorios,
  });

  final Future<Mudanca> Function(Argumentos) preparar;
}

// ---------- esquema dos parâmetros ----------
Map<String, Object?> texto(String descricao, {List<String>? opcoes}) => {
  'type': 'string',
  'description': descricao,
  'enum': ?opcoes,
};

Map<String, Object?> numeroDe(String descricao) => {
  'type': 'number',
  'description': descricao,
};

Map<String, Object?> logico(String descricao) => {
  'type': 'boolean',
  'description': descricao,
};

// ---------- leitura dos argumentos ----------
extension LeituraDeArgumentos on Argumentos {
  String? textoOpcional(String chave) {
    final v = this[chave]?.toString().trim() ?? '';
    return v.isEmpty ? null : v;
  }

  String textoDe(String chave) =>
      textoOpcional(chave) ??
      (throw ErroFerramenta(textos.informeChave(chave)));

  double? numeroOpcional(String chave) {
    final v = this[chave];
    if (v == null) return null;
    final n = v is num ? v.toDouble() : lerNumero(v.toString());
    if (n == null || !n.isFinite) {
      throw ErroFerramenta(textos.precisaSerNumero(chave));
    }
    return n;
  }

  /// Número obrigatório dentro de um intervalo.
  double numeroEntre(String chave, num minimo, num maximo) {
    final n =
        numeroOpcional(chave) ??
        (throw ErroFerramenta(textos.informeChave(chave)));
    if (n < minimo || n > maximo) {
      throw ErroFerramenta(textos.deveFicarEntre(chave, '$minimo', '$maximo'));
    }
    return n;
  }
}

/// Acha um item pelo nome, ignorando acentos; avisa quando é ambíguo.
T acharPorNome<T>(
  Iterable<T> itens,
  String Function(T) nomeDe,
  String busca,
  String tipo,
) {
  final termo = semAcento(busca.trim());
  final exato = itens.where((i) => semAcento(nomeDe(i)) == termo);
  if (exato.isNotEmpty) return exato.first;
  final parecidos = itens
      .where((i) => semAcento(nomeDe(i)).contains(termo))
      .toList();
  if (parecidos.length == 1) return parecidos.first;
  final opcoes = (parecidos.isEmpty ? itens : parecidos).map(nomeDe).join(', ');
  throw ErroFerramenta(
    parecidos.isEmpty
        ? textos.naoAchei(tipo, busca, opcoes)
        : textos.maisDeUm(tipo, busca, opcoes),
  );
}
