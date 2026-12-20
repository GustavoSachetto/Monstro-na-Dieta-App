import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/injection/injection.dart';
import 'core/injection/provedores.dart';
import 'core/ui/routes/shell.dart';
import 'core/ui/theme/app_theme.dart';
import 'core/ui/widgets/faixa_ambiente.dart';
import 'features/abertura/presentation/page/splash_page.dart';
import 'features/auth/presentation/page/login_page.dart';
import 'core/ui/l10n/l10n.dart';
import 'features/abertura/presentation/bloc/conexao_bloc.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/idioma/presentation/bloc/idioma_bloc.dart';

final _mensageiro = GlobalKey<ScaffoldMessengerState>();

class MonstroApp extends StatelessWidget {
  const MonstroApp({super.key});

  @override
  Widget build(BuildContext context) {
    void avisar(String texto) => _mensageiro.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
    getIt<ConexaoBloc>()
      ..aoReconectar = (() => avisar(textos.internetReconectada))
      ..aoDesconectar = (() => avisar(textos.internetDesconectada));
    return MultiBlocProvider(
      providers: provedoresDeBloc(),
      child: BlocBuilder<IdiomaBloc, IdiomaState>(
        builder: (_, idioma) => _app(idioma.locale),
      ),
    );
  }

  Widget _app(Locale locale) => MaterialApp(
    scaffoldMessengerKey: _mensageiro,
    title: 'Monstro na Dieta',
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    debugShowCheckedModeBanner: false,
    theme: temaDoApp(),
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
    home: SplashPage(
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (_, auth) => auth.logado ? const Shell() : const LoginPage(),
      ),
    ),
  );
}
