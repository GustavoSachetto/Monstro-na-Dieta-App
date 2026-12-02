import 'package:material_ui/material_ui.dart';

import 'core/di/injector.dart';
import 'core/routes/shell.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/faixa_ambiente.dart';
import 'features/abertura/presentation/splash_page.dart';
import 'features/auth/presentation/login_page.dart';
import 'core/l10n/l10n.dart';

/// Para avisos que podem surgir em qualquer tela.
final _mensageiro = GlobalKey<ScaffoldMessengerState>();

class MonstroApp extends StatelessWidget {
  const MonstroApp({super.key, required this.injector});

  final Injector injector;

  @override
  Widget build(BuildContext context) {
    void avisar(String texto) => _mensageiro.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
    injector.conexao
      ..aoReconectar = (() => avisar(textos.internetReconectada))
      ..aoDesconectar = (() => avisar(textos.internetDesconectada));
    return ListenableBuilder(
      listenable: injector.idioma,
      builder: (_, _) => _app(),
    );
  }

  Widget _app() => Deps(
    injector: injector,
    child: MaterialApp(
      scaffoldMessengerKey: _mensageiro,
      title: 'Monstro na Dieta',
      locale: injector.idioma.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      debugShowCheckedModeBanner: false,
      theme: temaDoApp(),
      // em monitores muito largos, o app para de esticar
      builder: (context, child) => FaixaDeAmbiente(
        child: ColoredBox(
          color: const Color(0xFFEEF1F0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: child,
            ),
          ),
        ),
      ),
      // confere o aparelho antes do login ou do app
      home: SplashPage(
        verificador: injector.verificador,
        onEntrarOffline: injector.conexao.entrarOffline,
        onAprovado: injector.conexao.iniciar,
        child: ListenableBuilder(
          listenable: injector.auth,
          builder: (_, _) =>
              injector.auth.logado ? const Shell() : const LoginPage(),
        ),
      ),
    ),
  );
}
