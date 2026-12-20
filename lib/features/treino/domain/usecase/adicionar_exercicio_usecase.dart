import 'package:injectable/injectable.dart';

import '../../../../core/consts/app_consts.dart';
import '../../../../core/utils/result.dart';
import '../entity/exercicio.dart';
import '../repository/treino_repository.dart';

@injectable
class AdicionarExercicioUseCase {
  final TreinoRepository _repository;

  const AdicionarExercicioUseCase(this._repository);

  Future<Result<void>> call(String nome, String repeticao, {String? letra}) =>
      attempt(() async {
        final exercicios = (await _repository.exercicios()).unwrap;
        final treinos =
            (await _repository.plano(ativo: true)).unwrap?.treinos ?? const [];
        final treino = letra == null
            ? treinos.firstOrNull
            : treinos.where((t) => t.letra == letra).firstOrNull;
        (await _repository.salvarExercicio(
          Exercicio(
            usuarioId: usuarioLocal,
            treinoId: treino?.id,
            nome: nome,
            repeticao: repeticao,
            ordem: exercicios.fold(0, (m, e) => e.ordem >= m ? e.ordem + 1 : m),
          ),
        )).unwrap;
      });
}
