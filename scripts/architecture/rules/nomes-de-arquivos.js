'use strict';

const { violacao } = require('../lib/violacao');
const { permitida } = require('../lib/excecoes');

const DECLARA_CASO_DE_USO = /^(?:abstract\s+)?class\s+\w+UseCase\b/m;

module.exports = {
  id: 'nomes-de-arquivos',
  titulo: 'convenções de nomes: repository, usecase e bloc',
  verificar({ arquivos, config }) {
    const achados = [];
    for (const a of arquivos) {
      if (a.info.tipo !== 'feature') continue;
      if (permitida(config, 'nomes-de-arquivos', a.relativo)) continue;
      const { camada, pasta } = a.info;
      const nome = a.relativo.split('/').pop();

      if (camada === 'domain' && pasta === 'repository' && nome.endsWith('_impl.dart')) {
        achados.push(violacao(a, 1, 'implementação de repositório pertence ao data'));
      }
      if (camada === 'data' && pasta === 'repository' && !nome.endsWith('_impl.dart')) {
        achados.push(violacao(a, 1, 'arquivo em data/repository deve terminar em _impl.dart'));
      }
      if (camada === 'domain' && pasta === 'usecase') {
        const declara = DECLARA_CASO_DE_USO.test(a.conteudo);
        if (declara && !nome.endsWith('_usecase.dart')) {
          achados.push(violacao(a, 1, 'arquivo com classe *UseCase deve terminar em _usecase.dart'));
        }
        if (nome.endsWith('_usecase.dart') && !declara) {
          achados.push(violacao(a, 1, 'arquivo _usecase.dart deve declarar uma classe *UseCase'));
        }
      }
      if (nome.endsWith('_bloc.dart')) {
        if (!(camada === 'presentation' && pasta === 'bloc')) {
          achados.push(violacao(a, 1, '*_bloc.dart deve ficar em presentation/bloc'));
        } else if (!/extends\s+(Cubit|Bloc)</.test(a.conteudo)) {
          achados.push(violacao(a, 1, 'arquivo _bloc.dart sem classe que estenda Cubit ou Bloc'));
        }
      }
      if (camada === 'domain' && /\bBuildContext\b|\bAppLocalizations\b/.test(a.conteudo)) {
        achados.push(violacao(a, 1, 'domain não recebe BuildContext nem AppLocalizations'));
      }
    }
    return achados;
  },
};
