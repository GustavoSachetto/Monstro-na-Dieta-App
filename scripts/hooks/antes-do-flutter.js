#!/usr/bin/env node
'use strict';

const { verificarArquitetura } = require('../architecture/executar');

const CHAMA_FLUTTER = /(^|[\s;&|(`])flutter(\.bat)?\s/;

function lerEntrada() {
  return new Promise((resolve) => {
    let dados = '';
    process.stdin.setEncoding('utf8');
    process.stdin.on('data', (parte) => (dados += parte));
    process.stdin.on('end', () => resolve(dados));
  });
}

async function main() {
  let comando = '';
  try {
    comando = JSON.parse(await lerEntrada()).tool_input?.command || '';
  } catch {
    return 0;
  }
  if (!CHAMA_FLUTTER.test(comando)) return 0;
  const verificacao = verificarArquitetura();
  if (verificacao.ok) return 0;
  console.error(verificacao.saida);
  console.error('Comando do Flutter bloqueado: corrija as violações da arquitetura antes.');
  return 2;
}

main().then((codigo) => process.exit(codigo));
