import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/l10n/failure_l10n.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Painel de recuperação de senha. Simulado: nenhum e-mail é enviado.
Future<void> folhaEsqueciSenha(BuildContext context, String email) =>
    abrirFolha<void>(
      context,
      context.l10n.esqueciSenha,
      (_) => _EsqueciSenha(email),
    );

class _EsqueciSenha extends StatefulWidget {
  const _EsqueciSenha(this.email);
  final String email;

  @override
  State<_EsqueciSenha> createState() => _EsqueciSenhaState();
}

class _EsqueciSenhaState extends State<_EsqueciSenha> {
  late final email = TextEditingController(text: widget.email);
  String? erro;
  var enviado = false;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: enviado
        ? [
            Aviso(context.l10n.recuperacaoSimulada),
            Botao(
              context.l10n.fechar,
              onTap: () => Navigator.of(context).pop(),
            ),
          ]
        : [
            Campo(
              context.l10n.emailDaConta,
              controller: email,
              dica: context.l10n.exemploEmail,
              erro: erro,
            ),
            Botao(
              context.l10n.enviarLink,
              onTap: () => setState(() {
                erro = context
                    .read<AuthBloc>()
                    .validarEmail(email.text)
                    ?.localizada;
                enviado = erro == null;
              }),
            ),
          ],
  );
}
