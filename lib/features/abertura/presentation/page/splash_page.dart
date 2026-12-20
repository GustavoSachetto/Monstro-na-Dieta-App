import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/widgets/responsivo.dart';
import '../../../../core/ui/theme/app_theme.dart';
import '../../../../core/ui/widgets/carregando.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../domain/entity/condicoes_aparelho.dart';
import '../bloc/conexao_bloc.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Tela de abertura: confere o aparelho e só então mostra [child].
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.child});

  final Widget child;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  /// Nulo enquanto verifica.
  CondicoesAparelho? condicoes;

  /// Falhou só por falta de rede.
  var podeSemRede = false;

  @override
  void initState() {
    super.initState();
    _verificar();
  }

  Future<void> _verificar() async {
    setState(() => condicoes = null);
    final minimo = Future<void>.delayed(const Duration(milliseconds: 800));
    final bloc = context.read<ConexaoBloc>();
    final verificadas = await bloc.verificarAparelho();
    await minimo;
    if (!mounted) return;
    if (verificadas.problemas.isEmpty) bloc.iniciar();
    setState(() {
      condicoes = verificadas;
      podeSemRede = verificadas.soFaltaInternet;
    });
  }

  @override
  Widget build(BuildContext context) {
    final atuais = condicoes;
    final falhas = atuais?.problemas;
    if (atuais != null && falhas!.isEmpty) return widget.child;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Estreito(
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
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 28),
                  if (falhas == null) ...[
                    const Center(child: Carregando()),
                    const SizedBox(height: 12),
                    Text(
                      context.l10n.verificandoAparelho,
                      textAlign: TextAlign.center,
                      style: estiloSub,
                    ),
                  ] else ...[
                    for (final falha in falhas)
                      Aviso(_descrever(falha, atuais!)),
                    const SizedBox(height: 8),
                    Botao(context.l10n.tentarDeNovo, onTap: _verificar),
                    if (podeSemRede) ...[
                      const SizedBox(height: 8),
                      Botao(
                        context.l10n.entrarOffline,
                        cor: Cores.campo,
                        corTexto: Cores.cinza,
                        onTap: () {
                          context.read<ConexaoBloc>().entrarOffline();
                          setState(
                            () => condicoes = const CondicoesAparelho(
                              temInternet: true,
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _descrever(ProblemaAparelho problema, CondicoesAparelho condicoes) =>
    switch (problema) {
      ProblemaAparelho.semInternet => textos.semConexaoInternet,
      ProblemaAparelho.poucoEspaco => textos.poucoEspaco(
        armazenamentoLivreMinimoMb,
        condicoes.livreMb ?? 0,
      ),
      ProblemaAparelho.memoriaInsuficiente => textos.memoriaInsuficiente,
    };
