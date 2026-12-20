import '../../../../core/utils/result.dart';

abstract interface class TutorialRepository {
  Future<Result<bool>> visto();

  Future<Result<void>> marcarVisto();
}
