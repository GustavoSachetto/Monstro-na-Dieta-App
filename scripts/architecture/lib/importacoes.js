'use strict';

const path = require('path');

const DIRETIVA = /^\s*(?:import|export)\s+(['"])(.+?)\1([^;]*);/gm;
const CONDICIONAL = /\bif\s*\([^)]*\)\s*(['"])(.+?)\1/g;

function extrairUris(conteudo) {
  const uris = [];
  for (const m of conteudo.matchAll(DIRETIVA)) {
    uris.push({ uri: m[2], linha: numeroDaLinha(conteudo, m.index) });
    for (const c of m[3].matchAll(CONDICIONAL)) {
      uris.push({ uri: c[2], linha: numeroDaLinha(conteudo, m.index) });
    }
  }
  return uris;
}

function numeroDaLinha(conteudo, indice) {
  return conteudo.slice(0, indice).split('\n').length;
}

function resolver(uri, arquivoRelativo, config) {
  if (uri.startsWith('dart:')) return { externo: uri };
  const prefixo = `package:${config.packageName}/`;
  if (uri.startsWith(prefixo)) return { interno: uri.slice(prefixo.length) };
  if (uri.startsWith('package:')) return { externo: uri };
  const destino = path.posix.normalize(
    path.posix.join(path.posix.dirname(arquivoRelativo), uri),
  );
  return { interno: destino };
}

function importacoesDe(conteudo, arquivoRelativo, config) {
  return extrairUris(conteudo).map(({ uri, linha }) => ({
    uri,
    linha,
    ...resolver(uri, arquivoRelativo, config),
  }));
}

module.exports = { importacoesDe };
