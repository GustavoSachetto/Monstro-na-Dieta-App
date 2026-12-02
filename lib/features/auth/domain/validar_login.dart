import '../../../core/l10n/l10n.dart';

/// Devolve a mensagem de erro, ou `null` se estiver tudo certo.
String? erroNoEmail(String email) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())
    ? null
    : textos.emailInvalido;

String? erroNaSenha(String senha) =>
    senha.length >= 4 ? null : textos.senhaCurta;
