import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/icone.dart';
import '../../../core/widgets/imagens.dart';
import '../../../core/widgets/lista_itens.dart';
import '../domain/medir_em_colheres.dart';
import '../domain/refeicao.dart';

Future<void> folhaNovaRefeicao(BuildContext context) =>
    abrirFolha<void>(context, 'Nova refeição', (_) => const _NovaRefeicao());

class _NovaRefeicao extends StatefulWidget {
  const _NovaRefeicao();

  @override
  State<_NovaRefeicao> createState() => _NovaRefeicaoState();
}

class _NovaRefeicaoState extends State<_NovaRefeicao> {
  final nome = TextEditingController();
  TextEditingController? percentual;
  String? erro;

  @override
  void dispose() {
    nome.dispose();
    percentual?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Deps.of(context).refeicoes;
    percentual ??= TextEditingController(
      text: '${(100 / (c.refeicoes.length + 1)).round()}',
    );
    return Column(
      children: [
        Campo('Nome', controller: nome, erro: erro),
        if (c.refeicoes.isNotEmpty)
          Campo(
            'Porcentagem da meta do dia',
            controller: percentual!,
            numerico: true,
          ),
        Botao(
          'Salvar',
          onTap: () async {
            final navegador = Navigator.of(context);
            final falha = await c.adicionar(
              nome.text,
              (lerNumero(percentual!.text) ?? 0).round(),
            );
            if (falha == null) {
              navegador.pop();
            } else if (mounted) {
              setState(() => erro = falha);
            }
          },
        ),
      ],
    );
  }
}

Future<void> folhaAdicionarAlimento(BuildContext context, Refeicao refeicao) {
  final deps = Deps.of(context);
  var termo = '';
  return abrirFolha<void>(context, 'Adicionar em ${refeicao.nome}', (folha) {
    return StatefulBuilder(
      builder: (folha, atualizar) {
        final opcoes = deps.alimentos.ativos
            .where(
              (a) =>
                  !refeicao.alimentos.any((x) => x.alimentoId == a.id) &&
                  Busca.combina(a.nome, termo),
            )
            .toList();
        return Column(
          children: [
            Busca(
              dica: 'Buscar alimento',
              onChanged: (t) => atualizar(() => termo = t),
            ),
            if (opcoes.isEmpty) const Vazio('Nenhum alimento encontrado.'),
            for (final a in opcoes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(
                  imagem: imagensDe(a.fotos, a.nome).firstOrNull,
                  reserva: Text(a.nome.substring(0, 1).toUpperCase()),
                ),
                title: Text(
                  a.nome,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${numero(a.qtdReferencia)} ${a.unidade.name} · ${a.kcal.round()} kcal',
                      style: estiloSub,
                    ),
                    SelosMacros(
                      p: numero(a.proteina),
                      c: numero(a.carbo),
                      g: numero(a.gordura),
                    ),
                  ],
                ),
                trailing: const CircleAvatar(
                  radius: 15,
                  backgroundColor: Cores.verde,
                  child: Icone('mais', tamanho: 16, cor: Colors.white),
                ),
                onTap: () {
                  Navigator.of(folha).pop();
                  deps.refeicoes.adicionarAlimento(refeicao, a.id!);
                },
              ),
          ],
        );
      },
    );
  });
}

Future<void> folhaColheres(
  BuildContext context,
  int alimentoId,
  double quantidade,
) {
  final deps = Deps.of(context);
  final alimento = deps.alimentos.porId(alimentoId)!;
  final campo = TextEditingController(text: numero(quantidade));
  return abrirFolha<void>(context, '${alimento.nome} em colheres', (folha) {
    return StatefulBuilder(
      builder: (folha, atualizar) {
        final qtd = lerNumero(campo.text) ?? 0;
        final colheres = colheresPorTamanho(deps.utensilios.todos);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Campo(
              'Quantidade (${alimento.unidade.name})',
              controller: campo,
              numerico: true,
              onChanged: (_) => atualizar(() {}),
            ),
            if (alimento.mlPorUnidade <= 0)
              const Vazio(
                'Esse alimento ainda não tem volume medido. Cadastre-o com as fotos com a trena.',
              )
            else if (colheres.isEmpty)
              const Vazio('Cadastre uma colher em Utensílios.')
            else ...[
              for (final c in colheres)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    c.nome,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${numero(c.capacidadeMl)} ml',
                    style: estiloSub,
                  ),
                  trailing: Text(
                    emColheres(alimento, qtd, c),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Cores.verde,
                    ),
                  ),
                ),
              const Text('Colher rasa, valor aproximado.', style: estiloSub),
            ],
            const SizedBox(height: 10),
            Botao(
              'Pedir ao Tonhão',
              cor: Cores.laranja,
              onTap: () {
                Navigator.of(folha).pop();
                deps.assistente.abrir();
                deps.assistente.enviar(
                  'Quantas colheres são ${numero(qtd > 0 ? qtd : alimento.qtdReferencia)} '
                  '${alimento.unidade.name} de ${alimento.nome}?',
                );
              },
            ),
          ],
        );
      },
    );
  });
}
