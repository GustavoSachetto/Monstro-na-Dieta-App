import 'package:injectable/injectable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../domain/repository/tutorial_repository.dart';
import '../datasource/local/tutorial_local_datasource.dart';

const _categoria = 'tutorial';

@LazySingleton(as: TutorialRepository)
class TutorialRepositoryImpl implements TutorialRepository {
  final TutorialLocalDataSource _local;

  TutorialRepositoryImpl(this._local);

  @override
  Future<Result<bool>> visto() => ErrorMapper.guard(_categoria, _local.visto);

  @override
  Future<Result<void>> marcarVisto() =>
      ErrorMapper.guard(_categoria, _local.marcarVisto);
}
