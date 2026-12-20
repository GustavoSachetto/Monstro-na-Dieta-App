'use strict';

const { spawnSync } = require('child_process');
const path = require('path');

function verificarArquitetura() {
  const resultado = spawnSync(
    process.execPath,
    [path.join(__dirname, 'check.js')],
    { encoding: 'utf8' },
  );
  return {
    ok: resultado.status === 0,
    saida: `${resultado.stdout || ''}${resultado.stderr || ''}`,
  };
}

module.exports = { verificarArquitetura };
