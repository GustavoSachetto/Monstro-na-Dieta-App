'use strict';

function violacao(arquivo, linha, mensagem) {
  return { arquivo: arquivo.caminho, linha, mensagem };
}

module.exports = { violacao };
