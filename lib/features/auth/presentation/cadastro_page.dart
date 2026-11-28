import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/widgets/comuns.dart';
import '../domain/validar_login.dart';

/// Criar conta. Como o login, é simulado: não há servidor e a senha não é
/// guardada.
class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final nome = TextEditingController();
  final email = TextEditingController();
  final senha = TextEditingController();
  final repetida = TextEditingController();
  String? erroNome, erroEmail, erroSenha, erroRepetida;

  @override
  void dispose() {
    for (final c in [nome, email, senha, repetida]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _criar() async {
    setState(() {
      erroNome = nome.text.trim().isEmpty ? 'Informe seu nome.' : null;
      erroEmail = erroNoEmail(email.text);
      erroSenha = erroNaSenha(senha.text);
      erroRepetida = senha.text == repetida.text
          ? null
          : 'As senhas não conferem.';
    });
    if ([erroNome, erroEmail, erroSenha, erroRepetida].any((e) => e != null)) {
      return;
    }
    final deps = Deps.of(context);
    final navegador = Navigator.of(context);
    FocusScope.of(context).unfocus();
    await deps.dieta.atualizarUsuario(nome: nome.text.trim());
    // volta ao início antes de entrar: o app troca o login pela tela principal
    navegador.popUntil((rota) => rota.isFirst);
    await deps.auth.entrar(email.text, senha.text);
  }

  Widget _senha(String rotulo, TextEditingController c, String? erro) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Rotulo(rotulo),
            CampoSenha(controller: c, erro: erro, dica: '****'),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Tela(
      children: [
        const BotaoVoltar(),
        const Titulo('Criar conta'),
        Campo('Nome', controller: nome, erro: erroNome),
        Campo(
          'E-mail',
          controller: email,
          dica: 'exemplo@gmail.com',
          erro: erroEmail,
        ),
        _senha('Senha', senha, erroSenha),
        _senha('Repita a senha', repetida, erroRepetida),
        Botao('Criar conta', onTap: _criar),
      ],
    ),
  );
}
