import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/responsivo.dart';
import '../../../core/di/injector.dart';
import '../../../core/l10n/idioma_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/datas.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../../tutorial/presentation/alvo_do_guia.dart';
import '../../../core/widgets/icone.dart';
import '../../auth/presentation/conta_card.dart';
import 'calendarios.dart';
import 'folha_data.dart';
import 'referencia_card.dart';
import 'treinei_card.dart';
import '../../../core/l10n/l10n.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key, this.conta = false});

  /// Abre no lado "Conta".
  final bool conta;

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  late final TextEditingController nome, idade, altura, peso, objetivo;
  var _pronto = false;

  /// Lado do alternador: dieta ou dados do usuário.
  late bool vendoConta = widget.conta;

  /// Reescreve os números com o separador decimal do novo idioma.
  Future<void> _trocarIdioma(Locale idioma) async {
    final deps = Deps.of(context);
    FocusScope.of(context).unfocus();
    await deps.idioma.definir(idioma);
    final c = deps.dieta;
    altura.text = numero(c.avaliacao.alturaCm);
    peso.text = numero(c.avaliacao.pesoKg);
    objetivo.text = numero(c.meta.pesoObjetivoKg);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pronto) return;
    _pronto = true;
    final c = Deps.of(context).dieta;
    nome = TextEditingController(text: c.usuario.nome);
    idade = TextEditingController(text: '${idadeEm(c.usuario.dataNascimento)}');
    altura = TextEditingController(text: numero(c.avaliacao.alturaCm));
    peso = TextEditingController(text: numero(c.avaliacao.pesoKg));
    objetivo = TextEditingController(text: numero(c.meta.pesoObjetivoKg));
  }

  @override
  void dispose() {
    for (final c in [nome, idade, altura, peso, objetivo]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _par(List<Widget> filhos) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final (i, f) in filhos.indexed) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: f),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final c = Deps.of(context).dieta;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => Tela(
        larga: true,
        children: [
          Titulo(context.l10n.configuracoes),
          Alternador<bool>(
            marcar: (conta, opcao) =>
                AlvoDoGuia(conta ? 'conta' : 'dieta', child: opcao),
            valor: vendoConta,
            opcoes: [
              OpcaoAlternador(false, context.l10n.dieta, icone: 'dieta'),
              OpcaoAlternador(true, context.l10n.conta, icone: 'usuario'),
            ],
            onChanged: (v) {
              FocusScope.of(context).unfocus();
              setState(() => vendoConta = v);
            },
          ),
          if (!vendoConta)
            const Grade(
              children: [
                // a ordem alterna entre as colunas
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [TreineiCard(), ReferenciaCard()],
                ),
                Calendarios(),
              ],
            )
          else
            Grade(
              children: [
                Cartao(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Campo(
                        context.l10n.nome,
                        controller: nome,
                        onChanged: (v) => c.atualizarUsuario(nome: v),
                      ),
                      _par([
                        Campo(
                          context.l10n.idade,
                          controller: idade,
                          numerico: true,
                          onChanged: (v) {
                            final n = int.tryParse(v);
                            if (n != null && n > 0 && n < 130) {
                              c.atualizarUsuario(idade: n);
                            }
                          },
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Rotulo(context.l10n.sexo),
                            Alternador<String>(
                              destacado: true,
                              valor: c.usuario.sexo,
                              opcoes: [
                                OpcaoAlternador('M', context.l10n.masculino),
                                OpcaoAlternador('F', context.l10n.feminino),
                              ],
                              onChanged: (v) => c.atualizarUsuario(sexo: v),
                            ),
                          ],
                        ),
                      ]),
                      Rotulo(context.l10n.dataUltimaAvaliacao),
                      Material(
                        color: Cores.campo,
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          title: Text(
                            porExtenso(c.avaliacao.data),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: const Icone('calendario', cor: Cores.verde),
                          onTap: () => folhaData(
                            context,
                            titulo: context.l10n.dataUltimaAvaliacao,
                            atual: c.avaliacao.data,
                            onEscolher: (d) => c.atualizarAvaliacao(data: d),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _par([
                        Campo(
                          context.l10n.alturaCm,
                          controller: altura,
                          numerico: true,
                          onChanged: (v) {
                            final n = lerNumero(v);
                            if (n != null) c.atualizarAvaliacao(alturaCm: n);
                          },
                        ),
                        Campo(
                          context.l10n.pesoAtual,
                          controller: peso,
                          numerico: true,
                          onChanged: (v) {
                            final n = lerNumero(v);
                            if (n != null && n > 0) {
                              c.atualizarAvaliacao(pesoKg: n);
                            }
                          },
                        ),
                        Campo(
                          context.l10n.pesoObjetivo,
                          controller: objetivo,
                          numerico: true,
                          onChanged: (v) {
                            final n = lerNumero(v);
                            if (n != null) c.atualizarMeta(pesoObjetivoKg: n);
                          },
                        ),
                      ]),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Cartao(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Rotulo(context.l10n.idioma),
                          Alternador<String>(
                            destacado: true,
                            valor: context.l10n.localeName,
                            opcoes: [
                              for (final MapEntry(:key, :value)
                                  in idiomas.entries)
                                OpcaoAlternador(key, value),
                            ],
                            onChanged: (v) => _trocarIdioma(Locale(v)),
                          ),
                        ],
                      ),
                    ),
                    const ContaCard(),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
