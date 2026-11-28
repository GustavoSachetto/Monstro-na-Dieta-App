import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/injector.dart';
import 'core/storage/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(isOptional: true);
  final (fabrica, caminho) = await fabricaDoBanco();
  final injector = Injector(await abrirBanco(fabrica, caminho));
  await injector.carregar();
  runApp(MonstroApp(injector: injector));
}
