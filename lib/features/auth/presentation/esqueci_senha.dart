import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/comuns.dart';
import '../domain/validar_login.dart';

/// Painel de recuperação de senha. Simulado: nenhum e-mail é enviado.
Future<void> folhaEsqueciSenha(BuildContext context, String email) =>
    abrirFolha<void>(context, 'Esqueci a senha', (_) => _EsqueciSenha(email));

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
            const Aviso(
              'Pedido registrado. A recuperação ainda é simulada: nenhum '
              'e-mail foi enviado.',
            ),
            Botao('Fechar', onTap: () => Navigator.of(context).pop()),
          ]
        : [
            Campo(
              'E-mail da conta',
              controller: email,
              dica: 'exemplo@gmail.com',
              erro: erro,
            ),
            Botao(
              'Enviar link',
              onTap: () => setState(() {
                erro = erroNoEmail(email.text);
                enviado = erro == null;
              }),
            ),
          ],
  );
}
