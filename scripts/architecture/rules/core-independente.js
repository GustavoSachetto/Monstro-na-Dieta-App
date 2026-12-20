'use strict';

const { violacao } = require('../lib/violacao');

module.exports = {
  id: 'core-independente',
  titulo: 'core de infraestrutura não depende de nenhuma feature',
  verificar({ arquivos, config }) {
    const achados = [];
    const doCore = arquivos.filter(
      (a) => a.info.tipo === 'core' && config.coreAreasWithoutFeatures.includes(a.info.area),
    );
    for (const arquivo of doCore) {
      for (const imp of arquivo.importacoes) {
        if (imp.interno && imp.interno.startsWith('features/')) {
          achados.push(
            violacao(arquivo, imp.linha, `core/${arquivo.info.area} não pode importar features: ${imp.uri}`),
          );
        }
        if (imp.interno && /^(app|main)\.dart$/.test(imp.interno)) {
          achados.push(violacao(arquivo, imp.linha, `core não pode importar ${imp.interno}`));
        }
      }
    }
    return achados;
  },
};
