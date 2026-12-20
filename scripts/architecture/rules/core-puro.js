'use strict';

const { violacao } = require('../lib/violacao');

module.exports = {
  id: 'core-puro',
  titulo: 'core/consts, core/error e core/utils são Dart puro (sem Flutter, UI ou plugins)',
  verificar({ arquivos, config }) {
    const achados = [];
    const puros = arquivos.filter(
      (a) => a.info.tipo === 'core' && config.pureCoreAreas.includes(a.info.area),
    );
    for (const arquivo of puros) {
      for (const imp of arquivo.importacoes) {
        if (imp.externo && !/^dart:/.test(imp.externo)) {
          achados.push(violacao(arquivo, imp.linha, `pacote externo em core puro: ${imp.uri}`));
        }
        if (imp.interno && /^core\/(ui|database|client|log|injection)\//.test(imp.interno)) {
          achados.push(violacao(arquivo, imp.linha, `core puro importa ${imp.interno}`));
        }
      }
    }
    return achados;
  },
};
