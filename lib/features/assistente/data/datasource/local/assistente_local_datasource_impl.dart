import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../../../core/consts/app_consts.dart';
import '../../model/assistente_models.dart';
import 'assistente_local_datasource.dart';

@LazySingleton(as: AssistenteLocalDataSource)
class AssistenteLocalDataSourceImpl implements AssistenteLocalDataSource {
  final Database _db;

  AssistenteLocalDataSourceImpl(this._db);

  static const _pedaco = 500 * 1024;

  @override
  Future<List<MensagemChatModel>> mensagens() async {
    final acoes = {
      for (final l in await _db.query('acao_proposta'))
        l['mensagem_id'] as int: AcaoPropostaModel.fromMap(l),
    };
    final fotos = <int, List<Uint8List>>{};
    for (final l in await _db.query('mensagem_foto', orderBy: 'id')) {
      fotos
          .putIfAbsent(l['mensagem_id'] as int, () => [])
          .add(l['dados'] as Uint8List);
    }
    final comAudio = {
      for (final l in await _db.query(
        'mensagem_audio',
        columns: ['mensagem_id'],
        where: 'parte = 0',
      ))
        l['mensagem_id'] as int,
    };
    return [
      for (final l in await _db.query(
        'mensagem_chat',
        where: 'usuario_id = ?',
        whereArgs: [usuarioLocal],
        orderBy: 'id',
      ))
        MensagemChatModel.fromMap(
          l,
          fotos: fotos[l['id']] ?? const [],
          temAudio: comAudio.contains(l['id']),
          acao: acoes[l['id']],
        ),
    ];
  }

  @override
  Future<void> adicionar(MensagemChatModel m) => _db.transaction((txn) async {
    final id = await txn.insert('mensagem_chat', m.toMap());
    for (final dados in m.fotos) {
      await txn.insert('mensagem_foto', {'mensagem_id': id, 'dados': dados});
    }
    final audio = m.audio;
    if (audio != null) {
      final total = audio.bytes.length;
      for (var inicio = 0, parte = 0; inicio < total; parte++) {
        final fim = inicio + _pedaco < total ? inicio + _pedaco : total;
        await txn.insert('mensagem_audio', {
          'mensagem_id': id,
          'parte': parte,
          'mime': audio.mime,
          'dados': Uint8List.sublistView(audio.bytes, inicio, fim),
        });
        inicio = fim;
      }
    }
    final a = m.acao;
    if (a != null) {
      await txn.insert('acao_proposta', a.toMap(id));
    }
  });

  @override
  Future<AudioModel?> audio(int mensagemId) async {
    final partes = await _db.query(
      'mensagem_audio',
      where: 'mensagem_id = ?',
      whereArgs: [mensagemId],
      orderBy: 'parte',
    );
    if (partes.isEmpty) return null;
    final bytes = BytesBuilder(copy: false);
    for (final p in partes) {
      bytes.add(p['dados'] as Uint8List);
    }
    return AudioModel(
      bytes: bytes.takeBytes(),
      mime: partes.first['mime'] as String,
    );
  }

  @override
  Future<List<ResumoConversaModel>> resumos() async => [
    for (final l in await _db.query(
      'resumo_conversa',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'ate_mensagem_id',
    ))
      ResumoConversaModel.fromMap(l),
  ];

  @override
  Future<void> salvarResumo(ResumoConversaModel r, int limite) =>
      _db.transaction((txn) async {
        final existentes = await txn.query(
          'resumo_conversa',
          columns: ['id'],
          where: 'usuario_id = ?',
          whereArgs: [usuarioLocal],
          orderBy: 'ate_mensagem_id',
        );
        final linha = {
          'usuario_id': usuarioLocal,
          'texto': r.texto,
          'ate_mensagem_id': r.ateMensagemId,
          'criado_em': DateTime.now().toIso8601String(),
        };
        if (existentes.length < limite) {
          await txn.insert('resumo_conversa', linha);
        } else {
          await txn.update(
            'resumo_conversa',
            linha,
            where: 'id = ?',
            whereArgs: [existentes.first['id']],
          );
        }
      });

  @override
  Future<void> responderAcao(
    int acaoId,
    String status, {
    List<String>? desfazer,
  }) => _db.update(
    'acao_proposta',
    {
      'status': status,
      'respondida_em': DateTime.now().toIso8601String(),
      'desfazer': desfazer == null ? null : jsonEncode(desfazer),
    },
    where: 'id = ?',
    whereArgs: [acaoId],
  );
}
