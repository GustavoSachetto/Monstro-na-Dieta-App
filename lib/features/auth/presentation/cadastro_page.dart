import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/di/injector.dart';
import '../../../core/widgets/comuns.dart';
import '../domain/validar_login.dart';
import 'termos.dart';

/// Criar conta. Como o login, é simulado: não há servidor e a senha não é
/// guardada.
class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  late final rascunho = Deps.of(context).auth.rascunho;
  late final nome = _campo(rascunho.nome, (v) => rascunho.nome = v);
  late final email = _campo(rascunho.email, (v) => rascunho.email = v);
  late final senha = _campo(rascunho.senha, (v) => rascunho.senha = v);
  late final repetida = _campo(rascunho.repetida, (v) => rascunho.repetida = v);
  String? erroNome, erroEmail, erroSenha, erroRepetida, erroTermos;

  /// Começa com o que estava no rascunho e o mantém em dia.
  TextEditingController _campo(String inicial, ValueChanged<String> guardar) {
    final c = TextEditingController(text: inicial);
    c.addListener(() => guardar(c.text));
    return c;
  }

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
      erroTermos = AppConfig.termos.isEmpty || rascunho.aceitouTermos
          ? null
          : 'Leia e aceite os termos para criar a conta.';
    });
    if ([
      erroNome,
      erroEmail,
      erroSenha,
      erroRepetida,
      erroTermos,
    ].any((e) => e != null)) {
      return;
    }
    final deps = Deps.of(context);
    final navegador = Navigator.of(context);
    FocusScope.of(context).unfocus();
    await deps.dieta.atualizarUsuario(nome: nome.text.trim());
    // conta criada: o rascunho não serve mais
    deps.auth.rascunho.limpar();
    // lidos antes de a tela ser descartada
    final (login, chave) = (email.text, senha.text);
    // volta ao início antes de entrar: o app troca o login pela tela principal
    navegador.popUntil((rota) => rota.isFirst);
    // conta nova sempre começa pelo guia
    deps.tutorial.rever();
    await deps.auth.entrar(login, chave);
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
        TituloComVoltar('Criar conta'),
        Campo('Nome', controller: nome, dica: 'Seu nome', erro: erroNome),
        Campo(
          'E-mail',
          controller: email,
          dica: 'exemplo@gmail.com',
          erro: erroEmail,
        ),
        _senha('Senha', senha, erroSenha),
        _senha('Repita a senha', repetida, erroRepetida),
        if (AppConfig.termos.isNotEmpty)
          AceiteDosTermos(
            termos: AppConfig.termos,
            aceito: rascunho.aceitouTermos,
            erro: erroTermos,
            onChanged: (v) => setState(() {
              rascunho.aceitouTermos = v;
              erroTermos = null;
            }),
          ),
        Botao('Criar conta', onTap: _criar),
      ],
    ),
  );
}
