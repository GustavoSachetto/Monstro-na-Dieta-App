import '../../features/assistente/presentation/bloc/assistente_bloc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/idioma/presentation/bloc/idioma_bloc.dart';
import '../../features/notificacoes/presentation/bloc/agenda_de_lembretes.dart';
import '../../features/tutorial/presentation/bloc/tutorial_bloc.dart';
import '../log/app_logger.dart';
import 'injection.dart';

Future<void> carregarDadosIniciais() async {
  await getIt<AppLogger>().iniciar();
  getIt<AgendaDeLembretes>();
  await getIt<IdiomaBloc>().carregar();
  await getIt<AuthBloc>().carregar();
  await getIt<AssistenteBloc>().recarregarDados();
  await getIt<AssistenteBloc>().carregar();
  await getIt<TutorialBloc>().carregar();
}
