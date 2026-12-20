'use strict';

const { violacao } = require('../lib/violacao');

module.exports = {
  id: 'entidades-sem-di',
  titulo: 'entidades e models não usam anotações de injeção de dependência',
  verificar({ arquivos }) {
    const achados = [];
    const alvo = arquivos.filter(
      (a) =>
        a.info.tipo === 'feature' &&
        ((a.info.camada === 'domain' && a.info.pasta === 'entity') ||
          (a.info.camada === 'data' && a.info.pasta === 'model')),
    );
    for (const arquivo of alvo) {
      for (const imp of arquivo.importacoes) {
        if (imp.externo && /^package:(injectable|get_it)\//.test(imp.externo)) {
          achados.push(violacao(arquivo, imp.linha, `entidade/model não usa DI: ${imp.uri}`));
        }
      }
    }
    return achados;
  },
};
