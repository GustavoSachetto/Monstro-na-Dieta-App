'use strict';

const { violacao } = require('../lib/violacao');

module.exports = {
  id: 'presentation-isolada',
  titulo: 'presentation nunca importa data (datasource, model, repository_impl) nem banco e cliente HTTP',
  verificar({ arquivos, config }) {
    const achados = [];
    const daPresentation = arquivos.filter(
      (a) =>
        (a.info.tipo === 'feature' && a.info.camada === 'presentation') ||
        (a.info.tipo === 'core' && a.info.area === 'ui'),
    );
    for (const arquivo of daPresentation) {
      for (const imp of arquivo.importacoes) {
        if (imp.externo) {
          if (/^package:(sqflite|sqflite_common|sqflite_common_ffi|http)\b/.test(imp.externo)) {
            achados.push(violacao(arquivo, imp.linha, `presentation não acessa ${imp.uri}`));
          }
          continue;
        }
        const partes = imp.interno.split('/');
        if (partes[0] === 'features' && partes[2] === 'data') {
          achados.push(violacao(arquivo, imp.linha, `presentation não importa data: ${imp.uri}`));
        }
        if (partes[0] === 'core' && config.presentationForbiddenCore.includes(partes[1])) {
          achados.push(
            violacao(arquivo, imp.linha, `presentation não importa core/${partes[1]}: ${imp.uri}`),
          );
        }
      }
    }
    return achados;
  },
};
