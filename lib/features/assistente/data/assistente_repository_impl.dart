import 'dart:convert';
import 'dart:typed_data';

import 'package:sqflite_common/sqlite_api.dart';

import '../../../core/config/ia_config.dart';
import '../../../core/domain/usuario_local.dart';
import '../domain/acao_proposta.dart';
import '../domain/assistente_repository.dart';
import '../domain/audio.dart';
import '../domain/mensagem_chat.dart';
import '../domain/resumo_conversa.dart';

class AssistenteRepositoryImpl implements AssistenteRepository {
  AssistenteRepositoryImpl(this._db);

  final Database _db;

  static const _pedaco = 500 * 1024;

  @override
  Future<List<MensagemChat>> mensagens() async {
    final acoes = {
      for (final l in await _db.query('acao_proposta'))
        l['mensagem_id'] as int: AcaoProposta(
          id: l['id'] as int,
          mensagemId: l['mensagem_id'] as int,
          tipo: l['tipo'] as String,
          parametros:
              jsonDecode(l['parametros'] as String) as Map<String, Object?>,
          status: StatusAcao.values.byName(l['status'] as String),
          respondidaEm: DateTime.tryParse(l['respondida_em'] as String? ?? ''),
          desfazer: [...jsonDecode(l['desfazer'] as String? ?? '[]') as List]
              .cast<String>(),
        ),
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
        MensagemChat(
          id: l['id'] as int,
          usuarioId: l['usuario_id'] as int,
          autor: Autor.values.byName(l['autor'] as String),
          tipo: TipoMensagem.values.byName(l['tipo'] as String),
          conteudo: semAnotacoes(l['conteudo'] as String),
          audioUrl: l['audio_url'] as String?,
          fotos: fotos[l['id']] ?? const [],
          temAudio: comAudio.contains(l['id']),
          duracaoSeg: l['duracao_seg'] as int?,
          criadoEm: DateTime.parse(l['criado_em'] as String),
          acao: acoes[l['id']],
        ),
    ];
  }

  @override
  Future<void> adicionar(MensagemChat m) => _db.transaction((txn) async {
    final id = await txn.insert('mensagem_chat', {
      'usuario_id': m.usuarioId,
      'autor': m.autor.name,
      'tipo': m.tipo.name,
      'conteudo': m.conteudo,
      'audio_url': m.audioUrl,
      'duracao_seg': m.duracaoSeg,
      'criado_em': m.criadoEm.toIso8601String(),
    });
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
      await txn.insert('acao_proposta', {
        'mensagem_id': id,
        'tipo': a.tipo,
        'parametros': jsonEncode(a.parametros),
        'status': a.status.name,
      });
    }
  });

  @override
  Future<AudioGravado?> audio(int mensagemId) async {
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
    return AudioGravado(
      bytes: bytes.takeBytes(),
      mime: partes.first['mime'] as String,
    );
  }

  @override
  Future<List<ResumoConversa>> resumos() async => [
    for (final l in await _db.query(
      'resumo_conversa',
      where: 'usuario_id = ?',
      whereArgs: [usuarioLocal],
      orderBy: 'ate_mensagem_id',
    ))
      ResumoConversa(
        texto: l['texto'] as String,
        ateMensagemId: l['ate_mensagem_id'] as int,
      ),
  ];

  @override
  Future<void> salvarResumo(ResumoConversa r) => _db.transaction((txn) async {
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
    if (existentes.length < IaConfig.maximoDeResumos) {
      await txn.insert('resumo_conversa', linha);
    } else {
      // cheio: o mais antigo dá lugar ao novo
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
    StatusAcao status, {
    List<String>? desfazer,
  }) => _db.update(
    'acao_proposta',
    {
      'status': status.name,
      'respondida_em': DateTime.now().toIso8601String(),
      'desfazer': desfazer == null ? null : jsonEncode(desfazer),
    },
    where: 'id = ?',
    whereArgs: [acaoId],
  );
}
