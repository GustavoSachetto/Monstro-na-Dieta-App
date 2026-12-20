abstract class AparelhoLocalDataSource {
  Future<(int?, int?)> memoria();

  Stream<void> get mudancasDeRede;
}
