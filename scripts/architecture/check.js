#!/usr/bin/env node
'use strict';

const config = require('./architecture.config');
const regras = require('./rules');
const { criarContexto } = require('./lib/contexto');
const { imprimir } = require('./lib/relatorio');

function main() {
  const filtro = process.argv.slice(2).filter((a) => !a.startsWith('-'));
  if (process.argv.includes('--list')) {
    for (const r of regras) console.log(`${r.id}  ${r.titulo}`);
    return 0;
  }
  const selecionadas = filtro.length ? regras.filter((r) => filtro.includes(r.id)) : regras;
  if (filtro.length && selecionadas.length === 0) {
    console.error(`Regra desconhecida. Use --list para ver as regras.`);
    return 2;
  }
  const contexto = criarContexto(config);
  const resultados = selecionadas.map((regra) => ({ regra, achados: regra.verificar(contexto) }));
  return imprimir(resultados) === 0 ? 0 : 1;
}

process.exit(main());
