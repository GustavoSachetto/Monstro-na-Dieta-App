import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/responsivo.dart';
import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/carregando.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/versao.dart';
import '../domain/validar_login.dart';
import 'cadastro_page.dart';
import 'esqueci_senha.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final senha = TextEditingController();
  String? erroEmail, erroSenha;

  @override
  void dispose() {
    email.dispose();
    senha.dispose();
    super.dispose();
  }

  void _entrar() {
    setState(() {
      erroEmail = erroNoEmail(email.text);
      erroSenha = erroNaSenha(senha.text);
    });
    if (erroEmail != null || erroSenha != null) return;
    FocusScope.of(context).unfocus();
    Deps.of(context).auth.entrar(email.text, senha.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Deps.of(context).auth;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Estreito(
              child: ListenableBuilder(
                listenable: auth,
                builder: (context, _) => AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 132,
                          height: 132,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Monstro na Dieta',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Rotulo('E-mail'),
                      TextField(
                        key: const Key('email'),
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          errorText: erroEmail,
                          hintText: 'exemplo@gmail.com',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Rotulo('Senha'),
                      CampoSenha(
                        key: const Key('senha'),
                        controller: senha,
                        erro: erroSenha,
                        dica: '****',
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _entrar(),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              folhaEsqueciSenha(context, email.text.trim()),
                          child: const Text('Esqueci a senha'),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Botao('Entrar', onTap: auth.entrando ? null : _entrar),
                      const SizedBox(height: 8),
                      Botao.claro(
                        'Criar conta',
                        onTap: auth.entrando
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const CadastroPage(),
                                ),
                              ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            Expanded(child: Divider(color: Cores.borda)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text('ou', style: estiloSub),
                            ),
                            Expanded(child: Divider(color: Cores.borda)),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: auth.entrando ? null : auth.entrarComGoogle,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(alturaPadrao),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          side: const BorderSide(
                            color: Cores.borda,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          foregroundColor: Cores.texto,
                        ),
                        child: auth.entrando
                            ? const Carregando(largura: 80)
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'G',
                                    style: TextStyle(
                                      color: Color(0xFF4285F4),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Continuar com o Google',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const VersaoApp(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
