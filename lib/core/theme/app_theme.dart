import 'package:material_ui/material_ui.dart';

/// Altura comum dos campos e dos botões de largura total.
const alturaPadrao = 50.0;

abstract final class Cores {
  static const verde = Color(0xFF1F8A5B);
  static const verdeEscuro = Color(0xFF14603F);
  static const verdeClaro = Color(0xFFE6F4ED);
  static const laranja = Color(0xFFF0793E);
  static const laranjaEscuro = Color(0xFFB94A12);
  static const texto = Color(0xFF1D2521);
  static const cinza = Color(0xFF6B7771);
  static const borda = Color(0xFFDCE3DF);
  static const campo = Color(0xFFF1F5F3);
  static const vermelho = Color(0xFFBB4444);
  static const aviso = Color(0xFFFFF4D6);
  static const avisoTexto = Color(0xFF7A5600);
}

ThemeData temaDoApp() {
  OutlineInputBorder borda(Color cor) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: cor, width: 1.5),
  );
  final base = ThemeData(
    fontFamily: 'PlusJakartaSans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Cores.verde,
      primary: Cores.verde,
    ),
    scaffoldBackgroundColor: Colors.white,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Cores.texto,
      displayColor: Cores.texto,
    ),
    // mesmas alturas no celular e no navegador
    visualDensity: VisualDensity.standard,
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Cores.campo,
      isDense: true,
      // com a linha de 24, o campo fica na altura padrão
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: borda(Colors.transparent),
      focusedBorder: borda(Cores.verde),
      errorBorder: borda(Cores.vermelho),
      focusedErrorBorder: borda(Cores.vermelho),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
  );
}
