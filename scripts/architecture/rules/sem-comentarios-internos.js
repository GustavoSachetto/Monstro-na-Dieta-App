'use strict';

const { violacao } = require('../lib/violacao');

module.exports = {
  id: 'sem-comentarios-internos',
  titulo: 'sem comentários dentro de blocos de código (só /// de declaração é permitido)',
  verificar({ arquivos }) {
    const achados = [];
    for (const a of arquivos) {
      a.linhas.forEach((linha, i) => {
        const t = linha.trim();
        const indentacao = linha.length - linha.trimStart().length;
        const direto = t.startsWith('//') && !t.startsWith('///');
        const docInterno = t.startsWith('///') && indentacao >= 4;
        const liberado = /^\/\/\s*(ignore|ignore_for_file|coverage|dart format)/.test(t);
        if ((direto && !liberado) || docInterno) {
          achados.push(violacao(a, i + 1, 'comentário em bloco interno'));
          return;
        }
        const final = linha.match(/^(.*?\S)\s+\/\/\s.*$/);
        if (final && !/['"]/.test(final[1]) && !t.startsWith('///')) {
          achados.push(violacao(a, i + 1, 'comentário no fim da linha'));
        }
      });
    }
    return achados;
  },
};
