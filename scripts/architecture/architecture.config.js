'use strict';

module.exports = {
  packageName: 'monstro_na_dieta',
  libDir: 'lib',

  generatedFiles: [
    /^core\/injection\/injection\.config\.dart$/,
    /^l10n\//,
    /\.g\.dart$/,
    /\.freezed\.dart$/,
  ],

  layerFolders: {
    data: ['datasource', 'model', 'repository'],
    domain: ['entity', 'repository', 'usecase'],
    presentation: ['bloc', 'page', 'widget'],
  },

  pureCoreAreas: ['consts', 'error', 'utils'],

  coreAreasWithoutFeatures: [
    'client',
    'config',
    'consts',
    'database',
    'error',
    'log',
    'utils',
  ],

  domainAllowedCore: ['error', 'utils', 'consts'],

  domainAllowedExternal: [/^dart:/, /^package:injectable\//],

  dataForbiddenCore: ['ui', 'injection'],

  presentationForbiddenCore: ['database', 'client'],

  exceptions: {
    'domain-isolada': [
      {
        file: 'features/assistente/domain/entity/acao_proposta.dart',
        allow: 'core/ui/l10n/',
        reason: 'O agente devolve os textos das propostas já traduzidos.',
      },
      {
        file: 'features/assistente/domain/usecase/agente.dart',
        allow: 'core/ui/l10n/',
        reason: 'O agente devolve o texto da resposta já traduzido.',
      },
      {
        file: 'features/assistente/domain/usecase/ferramentas/escritas.dart',
        allow: 'core/ui/l10n/',
        reason: 'As ferramentas de escrita descrevem a mudança já traduzida.',
      },
    ],
    'data-isolada': [],
    'datasource-contrato': [
      {
        file: 'features/assistente/data/datasource/local/arquivo_audio_io.dart',
        reason: 'Auxiliar com import condicional por plataforma (celular e desktop).',
      },
      {
        file: 'features/assistente/data/datasource/local/arquivo_audio_web.dart',
        reason: 'Auxiliar com import condicional por plataforma (web).',
      },
    ],
    'nomes-de-arquivos': [
      {
        file: 'features/assistente/data/repository/modelo_gemini.dart',
        reason: 'Implementação do ModeloIa, sem sufixo _impl.',
      },
    ],
  },
};
