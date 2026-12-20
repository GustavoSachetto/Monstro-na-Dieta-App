import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import '../error/error_mapper.dart';
import '../log/app_logger.dart';
import 'injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies({
  String environment = Environment.prod,
}) async {
  await getIt.init(environment: environment);
  final log = getIt<AppLogger>();
  ErrorMapper.aoCapturar = (categoria, erro) => log.erro(
    categoria,
    'falha_em_$categoria',
    erro: erro,
    atributos: {'camada': 'repositorio'},
  );
}
