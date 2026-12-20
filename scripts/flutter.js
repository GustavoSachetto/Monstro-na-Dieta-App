#!/usr/bin/env node
'use strict';

const { spawnSync } = require('child_process');
const path = require('path');
const { verificarArquitetura } = require('./architecture/executar');

const raiz = path.resolve(__dirname, '..');

function main() {
  const argumentos = process.argv.slice(2);
  const verificacao = verificarArquitetura();
  process.stdout.write(verificacao.saida);
  if (!verificacao.ok) {
    console.error('\nFlutter não foi executado: corrija as violações da arquitetura.');
    return 1;
  }
  const resultado = spawnSync('flutter', argumentos, {
    cwd: raiz,
    stdio: 'inherit',
    shell: true,
  });
  return resultado.status === null ? 1 : resultado.status;
}

process.exit(main());
