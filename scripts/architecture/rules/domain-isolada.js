'use strict';

const { violacao } = require('../lib/violacao');
const { permitida } = require('../lib/excecoes');

module.exports = {
  id: 'domain-isolada',
  titulo: 'domain não depende de data, presentation, UI, banco, rede nem pacotes de plataforma',
  verificar({ arquivos, config }) {
    const achados = [];
    const doDomain = arquivos.filter(
      (a) => a.info.tipo === 'feature' && a.info.camada === 'domain',
    );
    for (const arquivo of doDomain) {
      for (const imp of arquivo.importacoes) {
        if (imp.externo) {
          if (!config.domainAllowedExternal.some((rx) => rx.test(imp.externo))) {
            achados.push(
              violacao(arquivo, imp.linha, `pacote externo não permitido no domain: ${imp.uri}`),
            );
          }
          continue;
        }
        const destino = imp.interno;
        if (permitida(config, 'domain-isolada', arquivo.relativo, destino)) continue;
        const partes = destino.split('/');
        if (partes[0] === 'core') {
          const area = partes[1] || '';
          if (!config.domainAllowedCore.includes(area)) {
            achados.push(
              violacao(arquivo, imp.linha, `domain não pode importar core/${area}: ${imp.uri}`),
            );
          }
        } else if (partes[0] === 'features') {
          if (partes[2] !== 'domain') {
            achados.push(
              violacao(arquivo, imp.linha, `domain só importa domain de features: ${imp.uri}`),
            );
          }
        } else {
          achados.push(violacao(arquivo, imp.linha, `import fora de core e features: ${imp.uri}`));
        }
      }
    }
    return achados;
  },
};
