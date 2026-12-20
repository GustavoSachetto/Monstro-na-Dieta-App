'use strict';

const fs = require('fs');
const path = require('path');

const raiz = path.resolve(__dirname, '..', '..', '..');

function listar(pasta, filtro) {
  const resultado = [];
  for (const entrada of fs.readdirSync(pasta, { withFileTypes: true })) {
    const caminho = path.join(pasta, entrada.name);
    if (entrada.isDirectory()) resultado.push(...listar(caminho, filtro));
    else if (!filtro || filtro(caminho)) resultado.push(caminho);
  }
  return resultado;
}

function relativoAoLib(caminhoAbsoluto, libDir) {
  return path
    .relative(path.join(raiz, libDir), caminhoAbsoluto)
    .split(path.sep)
    .join('/');
}

function ler(caminhoAbsoluto) {
  return fs.readFileSync(caminhoAbsoluto, 'utf8');
}

module.exports = { raiz, listar, relativoAoLib, ler };
