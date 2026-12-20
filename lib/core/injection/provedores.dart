import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/abertura/presentation/bloc/conexao_bloc.dart';
import '../../features/alimentos/presentation/bloc/alimentos_bloc.dart';
import '../../features/assistente/presentation/bloc/assistente_bloc.dart';
import '../../features/assistente/presentation/bloc/reproducao_bloc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/dieta/presentation/bloc/dieta_bloc.dart';
import '../../features/idioma/presentation/bloc/idioma_bloc.dart';
import '../../features/refeicoes/presentation/bloc/refeicoes_bloc.dart';
import '../../features/treino/presentation/bloc/treino_bloc.dart';
import '../../features/tutorial/presentation/bloc/tutorial_bloc.dart';
import '../../features/utensilios/presentation/bloc/utensilios_bloc.dart';
import 'injection.dart';

List<BlocProvider> provedoresDeBloc() => [
  BlocProvider<IdiomaBloc>.value(value: getIt<IdiomaBloc>()),
  BlocProvider<ConexaoBloc>.value(value: getIt<ConexaoBloc>()),
  BlocProvider<AuthBloc>.value(value: getIt<AuthBloc>()),
  BlocProvider<DietaBloc>.value(value: getIt<DietaBloc>()),
  BlocProvider<AlimentosBloc>.value(value: getIt<AlimentosBloc>()),
  BlocProvider<UtensiliosBloc>.value(value: getIt<UtensiliosBloc>()),
  BlocProvider<RefeicoesBloc>.value(value: getIt<RefeicoesBloc>()),
  BlocProvider<TreinoBloc>.value(value: getIt<TreinoBloc>()),
  BlocProvider<AssistenteBloc>.value(value: getIt<AssistenteBloc>()),
  BlocProvider<ReproducaoBloc>.value(value: getIt<ReproducaoBloc>()),
  BlocProvider<TutorialBloc>.value(value: getIt<TutorialBloc>()),
];
