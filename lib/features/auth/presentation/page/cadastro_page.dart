import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../../../dieta/presentation/bloc/dieta_bloc.dart';
import '../../../tutorial/presentation/bloc/tutorial_bloc.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/l10n/failure_l10n.dart';
import 'termos.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Criar conta. Como o login, é simulado: não há servidor e a senha não é
/// guardada.
class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  late final rascunho = context.read<AuthBloc>().rascunho;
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
      erroNome = nome.text.trim().isEmpty ? textos.informeSeuNome : null;
      erroEmail = context.read<AuthBloc>().validarEmail(email.text)?.localizada;
      erroSenha = context.read<AuthBloc>().validarSenha(senha.text)?.localizada;
      erroRepetida = senha.text == repetida.text
          ? null
          : textos.senhasNaoConferem;
      erroTermos = AppConfig.termos.isEmpty || rascunho.aceitouTermos
          ? null
          : textos.aceiteOsTermos;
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
    final dieta = context.read<DietaBloc>();
    final auth = context.read<AuthBloc>();
    final tutorial = context.read<TutorialBloc>();
    final navegador = Navigator.of(context);
    FocusScope.of(context).unfocus();
    await dieta.atualizarUsuario(nome: nome.text.trim());
    auth.rascunho.limpar();
    final (login, chave) = (email.text, senha.text);
    navegador.popUntil((rota) => rota.isFirst);
    tutorial.rever();
    await auth.entrar(login, chave);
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
        TituloComVoltar(context.l10n.criarConta),
        Campo(
          context.l10n.nome,
          controller: nome,
          dica: context.l10n.seuNome,
          erro: erroNome,
        ),
        Campo(
          context.l10n.email,
          controller: email,
          dica: context.l10n.exemploEmail,
          erro: erroEmail,
        ),
        _senha(context.l10n.senha, senha, erroSenha),
        _senha(context.l10n.repitaSenha, repetida, erroRepetida),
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
        Botao(context.l10n.criarConta, onTap: _criar),
      ],
    ),
  );
}
