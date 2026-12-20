'use strict';

const { violacao } = require('../lib/violacao');
const { permitida } = require('../lib/excecoes');

const PACOTES_DE_UI = [/^package:flutter\/(widgets|material|cupertino)\.dart$/, /^package:material_ui\//, /^package:flutter_bloc\//];

module.exports = {
  id: 'data-isolada',
  titulo: 'data não depende de presentation, UI, textos traduzidos nem do container de DI',
  verificar({ arquivos, config }) {
    const achados = [];
    const daData = arquivos.filter(
      (a) => a.info.tipo === 'feature' && a.info.camada === 'data',
    );
    for (const arquivo of daData) {
      for (const imp of arquivo.importacoes) {
        if (imp.externo) {
          if (PACOTES_DE_UI.some((rx) => rx.test(imp.externo)) || /^package:get_it\//.test(imp.externo)) {
            achados.push(violacao(arquivo, imp.linha, `pacote não permitido no data: ${imp.uri}`));
          }
          continue;
        }
        if (permitida(config, 'data-isolada', arquivo.relativo, imp.interno)) continue;
        const partes = imp.interno.split('/');
        if (partes[0] === 'core' && config.dataForbiddenCore.includes(partes[1])) {
          achados.push(violacao(arquivo, imp.linha, `data não pode importar core/${partes[1]}: ${imp.uri}`));
        }
        if (partes[0] === 'features' && partes[2] === 'presentation') {
          achados.push(violacao(arquivo, imp.linha, `data não pode importar presentation: ${imp.uri}`));
        }
        if (partes[0] === 'app.dart' || partes[0] === 'main.dart') {
          achados.push(violacao(arquivo, imp.linha, `data não pode importar ${partes[0]}`));
        }
      }
    }
    return achados;
  },
};
