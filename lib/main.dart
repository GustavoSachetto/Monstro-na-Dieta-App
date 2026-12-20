import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/injection/injection.dart';
import 'core/injection/carga_inicial.dart';
import 'core/log/app_logger.dart';
import 'core/log/erros_globais.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(isOptional: true);
  await configureDependencies();
  registrarErrosGlobais(getIt<AppLogger>());
  await carregarDadosIniciais();
  runApp(const MonstroApp());
}
