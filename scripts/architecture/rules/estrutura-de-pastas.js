'use strict';

const fs = require('fs');
const path = require('path');
const { raiz } = require('../lib/arquivos');

module.exports = {
  id: 'estrutura-de-pastas',
  titulo: 'cada feature tem só data/domain/presentation, com as subpastas previstas',
  verificar({ config }) {
    const achados = [];
    const features = path.join(raiz, config.libDir, 'features');
    const subpastas = (caminho) =>
      fs
        .readdirSync(caminho, { withFileTypes: true })
        .filter((e) => e.isDirectory())
        .map((e) => e.name);
    const arquivosSoltos = (caminho) =>
      fs
        .readdirSync(caminho, { withFileTypes: true })
        .filter((e) => e.isFile())
        .map((e) => e.name);
    const rel = (c) => path.relative(raiz, c).split(path.sep).join('/');

    for (const feature of subpastas(features)) {
      const pastaFeature = path.join(features, feature);
      for (const nome of arquivosSoltos(pastaFeature)) {
        achados.push({ arquivo: rel(path.join(pastaFeature, nome)), linha: 1, mensagem: 'arquivo solto na raiz da feature' });
      }
      for (const camada of subpastas(pastaFeature)) {
        const permitidas = config.layerFolders[camada];
        if (!permitidas) {
          achados.push({
            arquivo: rel(path.join(pastaFeature, camada)),
            linha: 1,
            mensagem: `pasta "${camada}" não é uma camada (use data, domain ou presentation)`,
          });
          continue;
        }
        const pastaCamada = path.join(pastaFeature, camada);
        for (const nome of arquivosSoltos(pastaCamada)) {
          achados.push({ arquivo: rel(path.join(pastaCamada, nome)), linha: 1, mensagem: `arquivo solto na raiz de ${camada}` });
        }
        for (const pasta of subpastas(pastaCamada)) {
          if (!permitidas.includes(pasta)) {
            achados.push({
              arquivo: rel(path.join(pastaCamada, pasta)),
              linha: 1,
              mensagem: `pasta "${pasta}" não existe em ${camada} (permitidas: ${permitidas.join(', ')})`,
            });
          }
        }
      }
    }
    return achados;
  },
};
