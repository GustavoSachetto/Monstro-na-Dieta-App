import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/condicoes_aparelho.dart';

/// Acompanha a internet enquanto o app está aberto: testa quando o aparelho
/// avisa que a rede mudou e, por garantia, de tempos em tempos.
class ConexaoController extends ChangeNotifier {
  ConexaoController(this._verificador, {this.consultarSempre = true});

  final VerificadorAparelho _verificador;

  /// Falso nos testes: sem consultas periódicas enquanto há rede.
  final bool consultarSempre;

  /// Sem rede a espera é curta, para voltar logo; com rede, poupa bateria.
  static const _semRede = Duration(seconds: 10);
  static const _comRede = Duration(seconds: 30);

  /// Sem rede, o Tonhão e os cadastros por foto ficam de fora.
  bool semInternet = false;

  VoidCallback? aoReconectar;
  VoidCallback? aoDesconectar;

  Timer? _consulta;
  StreamSubscription<void>? _aviso;
  var _verificando = false;

  void iniciar() {
    if (_aviso != null) return;
    _aviso = _verificador.mudancasDeRede.listen((_) => verificar());
    _agendar();
  }

  void entrarOffline() {
    semInternet = true;
    notifyListeners();
    iniciar();
    _agendar();
  }

  void _agendar() {
    _consulta?.cancel();
    if (!semInternet && !consultarSempre) return;
    _consulta = Timer.periodic(
      semInternet ? _semRede : _comRede,
      (_) => verificar(),
    );
  }

  Future<void> verificar() async {
    if (_verificando) return;
    _verificando = true;
    try {
      // rede ligada não basta: só vale se a internet responder
      var tem = await _verificador.temInternet();
      if (!tem && !semInternet) {
        // uma falha isolada não derruba: confirma antes de avisar
        await Future<void>.delayed(const Duration(seconds: 2));
        tem = await _verificador.temInternet();
      }
      if (tem != semInternet) return; // nada mudou
      semInternet = !tem;
      _agendar();
      notifyListeners();
      (tem ? aoReconectar : aoDesconectar)?.call();
    } finally {
      _verificando = false;
    }
  }

  @override
  void dispose() {
    _consulta?.cancel();
    _aviso?.cancel();
    super.dispose();
  }
}
