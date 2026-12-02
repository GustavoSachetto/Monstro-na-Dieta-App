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
import '../../../core/l10n/l10n.dart';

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
                      Rotulo(context.l10n.email),
                      TextField(
                        key: const Key('email'),
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          errorText: erroEmail,
                          hintText: context.l10n.exemploEmail,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Rotulo(context.l10n.senha),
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
                          child: Text(context.l10n.esqueciSenha),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Botao(
                        context.l10n.entrar,
                        onTap: auth.entrando ? null : _entrar,
                      ),
                      const SizedBox(height: 8),
                      Botao.claro(
                        context.l10n.criarConta,
                        onTap: auth.entrando
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const CadastroPage(),
                                ),
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            const Expanded(child: Divider(color: Cores.borda)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(context.l10n.ou, style: estiloSub),
                            ),
                            const Expanded(child: Divider(color: Cores.borda)),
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
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'G',
                                    style: TextStyle(
                                      color: Color(0xFF4285F4),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      context.l10n.continuarGoogle,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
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
