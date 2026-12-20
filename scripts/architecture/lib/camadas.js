'use strict';

function classificar(relativo) {
  const partes = relativo.split('/');
  if (partes[0] === 'core' && partes.length > 2) {
    return { tipo: 'core', area: partes[1] };
  }
  if (partes[0] === 'core') return { tipo: 'core', area: '' };
  if (partes[0] === 'features' && partes.length > 3) {
    return {
      tipo: 'feature',
      feature: partes[1],
      camada: partes[2],
      pasta: partes.length > 4 ? partes[3] : '',
      subpasta: partes.length > 5 ? partes[4] : '',
    };
  }
  return { tipo: 'raiz' };
}

module.exports = { classificar };
