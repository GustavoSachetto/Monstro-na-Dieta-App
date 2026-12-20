'use strict';

const path = require('path');
const { raiz, listar, relativoAoLib, ler } = require('./arquivos');
const { classificar } = require('./camadas');
const { importacoesDe } = require('./importacoes');

function criarContexto(config) {
  const pastaLib = path.join(raiz, config.libDir);
  const arquivos = listar(pastaLib, (c) => c.endsWith('.dart'))
    .map((caminho) => {
      const relativo = relativoAoLib(caminho, config.libDir);
      const conteudo = ler(caminho);
      return {
        relativo,
        caminho: `${config.libDir}/${relativo}`,
        conteudo,
        linhas: conteudo.split(/\r?\n/),
        info: classificar(relativo),
        importacoes: importacoesDe(conteudo, relativo, config),
        gerado: config.generatedFiles.some((rx) => rx.test(relativo)),
      };
    })
    .filter((a) => !a.gerado);

  return { config, arquivos, pastaLib };
}

module.exports = { criarContexto };
