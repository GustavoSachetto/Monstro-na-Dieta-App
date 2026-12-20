import 'package:injectable/injectable.dart';

import '../ferramenta.dart';
import 'consultas.dart';
import 'escritas.dart';
import 'fontes.dart';

@lazySingleton
class CatalogoDeFerramentas {
  const CatalogoDeFerramentas(this._fontes);

  final Fontes _fontes;

  List<Ferramenta> get todas => [...consultas(_fontes), ...escritas(_fontes)];
}
