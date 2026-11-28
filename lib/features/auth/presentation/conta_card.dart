import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/versao.dart';
import '../../suporte/presentation/suporte_page.dart';
import '../domain/sessao.dart';
import '../domain/validar_login.dart';

/// Dados de acesso: e-mail (só leitura), senha (simulada) e sair.
class ContaCard extends StatefulWidget {
  const ContaCard({super.key});

  @override
  State<ContaCard> createState() => _ContaCardState();
}

class _ContaCardState extends State<ContaCard> {
  String? aviso;

  Future<void> _trocarSenha() async {
    final trocou = await abrirFolha<bool>(
      context,
      'Alterar senha',
      (_) => const _NovaSenha(),
    );
    if (trocou == true && mounted) {
      setState(() => aviso = 'Senha alterada (simulação: nada é guardado).');
    }
  }

  Future<void> _confirmarSaida() async {
    final deps = Deps.of(context);
    final sair = await abrirFolha<bool>(
      context,
      'Sair da conta',
      (folha) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Quer mesmo sair? Seus dados continuam salvos neste aparelho.',
            style: TextStyle(color: Cores.cinza, height: 1.5),
          ),
          const SizedBox(height: 16),
          Botao(
            'Sim, sair',
            cor: Cores.vermelho,
            onTap: () => Navigator.of(folha).pop(true),
          ),
          const SizedBox(height: 8),
          Botao.claro('Cancelar', onTap: () => Navigator.of(folha).pop(false)),
        ],
      ),
    );
    if (sair != true) return;
    deps.assistente.fechar();
    await deps.auth.sair();
  }

  @override
  Widget build(BuildContext context) {
    final deps = Deps.of(context);
    final google = deps.auth.sessao?.provedor == Provedor.google;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Cartao(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Conta',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              // o e-mail identifica a conta: só é mostrado
              Rotulo(google ? 'Conectado com o Google' : 'E-mail'),
              Text(deps.auth.sessao?.email ?? ''),
              if (!google) ...[
                const SizedBox(height: 12),
                Botao.claro('Alterar senha', onTap: _trocarSenha),
              ],
              if (aviso != null) ...[const SizedBox(height: 8), Aviso(aviso!)],
            ],
          ),
        ),
        Botao('Sair da conta', cor: Cores.vermelho, onTap: _confirmarSaida),
        const SizedBox(height: 8),
        Botao(
          'Dúvidas ou sugestões',
          cor: Cores.campo,
          corTexto: Cores.cinza,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SuportePage())),
        ),
        const SizedBox(height: 8),
        Botao(
          'Rever tutorial',
          cor: Cores.campo,
          corTexto: Cores.cinza,
          onTap: deps.tutorial.rever,
        ),
        const VersaoApp(),
      ],
    );
  }
}

class _NovaSenha extends StatefulWidget {
  const _NovaSenha();

  @override
  State<_NovaSenha> createState() => _NovaSenhaState();
}

class _NovaSenhaState extends State<_NovaSenha> {
  final nova = TextEditingController();
  final repetida = TextEditingController();
  String? erro;

  @override
  void dispose() {
    nova.dispose();
    repetida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(String rotulo, TextEditingController c, [String? falha]) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Rotulo(rotulo),
              CampoSenha(controller: c, erro: falha),
            ],
          ),
        );
    return Column(
      children: [
        campo('Nova senha', nova),
        campo('Repita a nova senha', repetida, erro),
        Botao(
          'Salvar',
          onTap: () {
            final falha =
                erroNaSenha(nova.text) ??
                (nova.text == repetida.text ? null : 'As senhas não conferem.');
            if (falha != null) {
              setState(() => erro = falha);
              return;
            }
            Navigator.of(context).pop(true);
          },
        ),
      ],
    );
  }
}
