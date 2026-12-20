'use strict';

const { violacao } = require('../lib/violacao');
const { permitida } = require('../lib/excecoes');

module.exports = {
  id: 'datasource-contrato',
  titulo: 'todo datasource tem contrato abstrato e implementação em arquivo _impl',
  verificar({ arquivos, config }) {
    const achados = [];
    const datasources = arquivos.filter(
      (a) => a.info.tipo === 'feature' && a.info.camada === 'data' && a.info.pasta === 'datasource',
    );
    const existentes = new Set(datasources.map((a) => a.relativo));
    for (const arquivo of datasources) {
      if (!['local', 'remote'].includes(arquivo.info.subpasta)) {
        achados.push(violacao(arquivo, 1, 'datasource deve ficar em local/ ou remote/'));
        continue;
      }
      if (permitida(config, 'datasource-contrato', arquivo.relativo)) continue;
      if (arquivo.relativo.endsWith('_impl.dart')) {
        const contrato = arquivo.relativo.replace(/_impl\.dart$/, '.dart');
        if (!existentes.has(contrato)) {
          achados.push(violacao(arquivo, 1, `falta o contrato ${contrato.split('/').pop()}`));
        }
        if (!/@(Lazy)?(Singleton|Injectable)|@injectable|@lazySingleton|@singleton/.test(arquivo.conteudo)) {
          achados.push(violacao(arquivo, 1, 'implementação sem anotação de injeção'));
        }
      } else if (!/\b(abstract|interface)\b/.test(arquivo.conteudo)) {
        achados.push(violacao(arquivo, 1, 'contrato do datasource deve ser abstract'));
      }
    }
    return achados;
  },
};
