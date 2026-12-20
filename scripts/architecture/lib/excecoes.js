'use strict';

function permitida(config, regra, arquivo, destino) {
  const lista = config.exceptions[regra] || [];
  return lista.some(
    (e) =>
      e.file === arquivo &&
      (e.allow === undefined || (destino || '').startsWith(e.allow)),
  );
}

module.exports = { permitida };
