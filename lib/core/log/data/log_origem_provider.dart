import '../entity/origem_log.dart';

abstract interface class LogOrigemProvider {
  Future<void> iniciar();

  Future<OrigemLog> origem();
}
