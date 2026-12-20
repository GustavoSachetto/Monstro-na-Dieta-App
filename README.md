# Monstro na Dieta

Um aplicativo simples e intuitivo de planejamento de dieta com inteligência artificial (IA), focado para ser adaptavel conforme as repentinas mudanças cotidianas, na qual você poderá contar com a IA para replanejar sua dieta a medida que os alimentos forem se esgotando.

- **Link Playstore:** https://play.google.com/store/apps/details?id=com.sachetto.monstro_na_dieta

## Construção

- Controle de notas de liberação / releases
- Seguimentação de ambientes via flags (DEMO, DEV, HML)
- Interface moderna e intuitiva junto da integração com IA (Gemini)
- Internacionalização oficial (escolha por idioma português ou inglês)
- Verificação de requisitos minimos de memória, armazenamento e conectividade na tela de splash
- Visualização de tutorial no primeiro uso do APP, junto da central de "Dúvidas ou Sugestões" CHAT SUPORTE
- Componentes reutilizaveis e customizaveis, junto de Clean Architecture separada por funcionalidade
- Tecnologias (Flutter e SQLite)


## Resultado
![alt text](docs/image.png)

## Arquitetura

Clean Architecture separada por funcionalidade (feature), com um core/ compartilhado. A injeção de dependências é automática com get_it + injectable, e o estado da tela usa flutter_bloc. 

Fluxo das camadas:
- Page / Widget -> Bloc -> UseCase -> Repository -> RepositoryImpl -> DataSource -> SQLite ou API

```
lib/
├── main.dart                     carrega o .env, configura a injeção e abre o app
├── app.dart                      MaterialApp, idioma e providers dos blocs
├── l10n/                         textos (.arb) e classes geradas pelo gen-l10n
├── core/
│   ├── client/                   RestClient (HTTP) e AuthInterceptor
│   ├── config/                   leitura do .env (ambiente, versão, chaves de IA)
│   ├── consts/                   endpoints e constantes (limites da IA, usuário local)
│   ├── database/                 SQLite: abertura, schema, migrações e seed
│   ├── error/                    exceptions, failures (FailureCode) e ErrorMapper
│   ├── injection/                injection.dart, register_module.dart e injection.config.dart (gerado)
│   ├── log/                      logs padronizados em JSON (eventos, lotes e AppLogger)
│   ├── ui/                       tema, rotas (shell), widgets, captura de fotos e l10n de apoio
│   └── utils/                    Result, datas e texto (Dart puro)
└── features/
    └── <feature>/
        ├── data/
        │   ├── datasource/       local/ e remote/: contrato abstrato + implementação _impl
        │   ├── model/            models com fromMap/toMap e conversão para a entidade
        │   └── repository/       implementações dos repositórios (*_impl.dart)
        ├── domain/
        │   ├── entity/           entidades e regras de negócio puras
        │   ├── repository/       contratos dos repositórios
        │   └── usecase/          um caso de uso por operação (*_usecase.dart)
        └── presentation/
            ├── bloc/             Cubits (*_bloc.dart) e seus estados
            ├── page/             telas
            └── widget/           componentes da feature
```

## Desenvolvimento

- Como rodar

```bash
cp .env.example .env
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # gera lib/core/injection/injection.config.dart
flutter devices           # lista os aparelhos disponíveis
node scripts/architecture/check.js # verificação automática da arquitetura
flutter run               # celular ou emulador conectado
```

- Gerar para publicação

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols/android         # APK ofuscado para instalar direto
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols/android   # AAB ofuscado para a Play Store
```

- Outros comandos

```bash
flutter analyze    # análise estática
flutter test       # testes
node scripts/architecture/check.js   # verifica a arquitetura (requer Node.js)
dart run build_runner build --delete-conflicting-outputs   # regenera a injeção de dependências (get_it + injectable)
flutter gen-l10n   # regenera os textos após editar os .arb em lib/l10n
flutter symbolize -i stacktrace.txt -d build/symbols/android/app.android-arm64.symbols   # simboliza stack traces
```

## Dependências

| Pacote | Versão | Para que serve |
|---|---|---|
| `flutter` | SDK | Framework do app |
| `flutter_localizations` | SDK | Componentes do Flutter em outros idiomas |
| `intl` | ^0.20.2 | Internacionalização e formatação |
| `material_ui` | ^1.1.0 | Componentes visuais Material |
| `cupertino_icons` | ^1.0.8 | Ícones no estilo iOS |
| `flutter_svg` | ^2.5.1 | Exibição de imagens SVG |
| `sqflite` | ^2.4.6 | Banco SQLite no Android e no iOS |
| `sqflite_common` | ^2.5.17 | API comum do SQLite |
| `sqflite_common_ffi` | ^2.4.7 | SQLite via FFI (desktop e testes) |
| `sqflite_common_ffi_web` | ^1.2.2 | SQLite na web |
| `path` | ^1.9.1 | Montagem de caminhos de arquivos |
| `camera` | ^0.12.2 | Captura pela câmera |
| `image_picker` | ^1.2.4 | Escolha de fotos |
| `record` | ^7.2.0 | Gravação de áudio |
| `audioplayers` | ^6.8.1 | Reprodução de áudio |
| `http` | ^1.6.0 | Chamadas à API do Gemini |
| `flutter_dotenv` | ^6.0.2 | Leitura do `.env` |
| `flutter_local_notifications` | 21.0.0 | Lembretes das refeições |
| `timezone` | ^0.11.2 | Fusos horários dos lembretes |
| `device_info_plus` | ^13.3.0 | Informações do aparelho |
| `connectivity_plus` | ^7.3.1 | Estado da conexão |
| `get_it` | ^9.3.0 | Localizador de serviços (container de injeção) |
| `injectable` | ^3.0.0 | Registro automático das dependências |
| `flutter_bloc` | ^9.1.4 | Estado das telas (`Cubit`) |
| `build_runner` (dev) | ^2.16.2 | Gera o `injection.config.dart` |
| `injectable_generator` (dev) | ^3.1.4 | Gerador do `injectable` |

## Variáveis de ambiente

| Variável | Descrição | Se ficar vazia |
|---|---|---|
| `GEMINI_API_KEY` | Chave da API do Gemini | O chat não responde |
| `GEMINI_MODEL` | Modelo principal do Gemini | Usa `gemini-3.6-flash` |
| `AMBIENTE` | `DEV`, `HML`, `DEMO` ou `PRD` | Usa `PRD` |
| `APP_VERSION` | Versão exibida no app | A versão não aparece |
| `APP_DESCRICAO` | Texto mostrado ao tocar na versão (português) | Sem descrição |
| `APP_DESCRICAO_EN` | O mesmo texto em inglês | Usa o português |
| `TERMOS_DE_USO` | Termos de uso (português) | Cadastro sem aceite dos termos |
| `TERMOS_DE_USO_EN` | Termos de uso em inglês | Usa o português |
