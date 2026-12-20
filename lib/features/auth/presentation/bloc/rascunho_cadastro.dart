/// O que já foi digitado em "Criar conta". Fica só na memória, nunca em disco:
/// some quando o app é fechado.
class RascunhoCadastro {
  String nome = '';
  String email = '';
  String senha = '';
  String repetida = '';

  bool aceitouTermos = false;

  void limpar() {
    nome = email = senha = repetida = '';
    aceitouTermos = false;
  }
}
