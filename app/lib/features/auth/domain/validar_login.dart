/// Devolve a mensagem de erro, ou `null` se estiver tudo certo.
String? erroNoEmail(String email) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())
    ? null
    : 'Informe um e-mail válido.';

String? erroNaSenha(String senha) =>
    senha.length >= 4 ? null : 'A senha precisa ter ao menos 4 caracteres.';
