import 'dart:math';

abstract final class GeradorDeIds {
  static final _aleatorio = Random.secure();

  static String _hex(int digitos) => List.generate(
    digitos,
    (_) => _aleatorio.nextInt(16).toRadixString(16),
  ).join();

  static String lote() {
    final h = _hex(32).split('');
    h[12] = '4';
    h[16] = '89ab'[_aleatorio.nextInt(4)];
    final s = h.join();
    return '${s.substring(0, 8)}-${s.substring(8, 12)}-${s.substring(12, 16)}'
        '-${s.substring(16, 20)}-${s.substring(20)}';
  }

  static String sessao() => 'sess_${_hex(6)}';

  static String evento() => 'evt_${_hex(12)}';
}
