'use strict';

const COR = process.stdout.isTTY
  ? { vermelho: '\x1b[31m', verde: '\x1b[32m', cinza: '\x1b[90m', fim: '\x1b[0m' }
  : { vermelho: '', verde: '', cinza: '', fim: '' };

function imprimir(resultados) {
  let total = 0;
  for (const { regra, achados } of resultados) {
    if (achados.length === 0) {
      console.log(`${COR.verde}OK${COR.fim}     ${regra.id}  ${COR.cinza}${regra.titulo}${COR.fim}`);
      continue;
    }
    total += achados.length;
    console.log(`${COR.vermelho}FALHOU${COR.fim} ${regra.id}  ${COR.cinza}${regra.titulo}${COR.fim}`);
    for (const a of achados) {
      console.log(`         ${a.arquivo}:${a.linha}  ${a.mensagem}`);
    }
  }
  console.log('');
  if (total === 0) {
    console.log(`${COR.verde}Arquitetura íntegra: ${resultados.length} regras verificadas.${COR.fim}`);
  } else {
    console.log(`${COR.vermelho}${total} violação(ões) em ${resultados.filter((r) => r.achados.length).length} regra(s).${COR.fim}`);
  }
  return total;
}

module.exports = { imprimir };
