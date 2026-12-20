import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../../../../core/consts/app_consts.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../foto/domain/entity/foto.dart';
import '../entity/maquina.dart';
import '../repository/treino_repository.dart';

@injectable
class AdicionarMaquinaUseCase {
  final TreinoRepository _repository;

  const AdicionarMaquinaUseCase(this._repository);

  Future<Result<void>> call(String nome, String grupo, Uint8List? foto) =>
      attempt(() async {
        final limpo = nome.trim();
        if (limpo.isEmpty) {
          throw const FailureException(
            ValidationFailure(FailureCode.maquinaNomeVazio),
          );
        }
        final maquinas = (await _repository.maquinas()).unwrap;
        if (maquinas.any((m) => m.nome.toLowerCase() == limpo.toLowerCase())) {
          throw const FailureException(
            ValidationFailure(FailureCode.maquinaNomeRepetida),
          );
        }
        final grupos = (await _repository.grupos()).unwrap;
        (await _repository.salvarMaquina(
          Maquina(
            usuarioId: usuarioLocal,
            grupo: grupos.firstWhere((g) => g.nome == grupo),
            nome: limpo,
            fotos: [
              if (foto != null)
                Foto(finalidade: FinalidadeFoto.capa, dados: foto),
            ],
          ),
        )).unwrap;
      });
}
