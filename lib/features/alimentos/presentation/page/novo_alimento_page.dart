import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/alimentos_bloc.dart';
import '../../../refeicoes/presentation/bloc/refeicoes_bloc.dart';
import '../../../../core/ui/l10n/formatadores.dart';

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/captura/captura_page.dart';
import '../../../foto/domain/entity/foto.dart';
import '../../../../core/consts/app_consts.dart';
import '../../../../core/utils/texto.dart';
import '../../../../core/ui/widgets/comuns.dart';
import '../../../../core/ui/widgets/imagens.dart';
import '../../domain/entity/alimento.dart';
import '../../../../core/ui/l10n/l10n.dart';

class NovoAlimentoPage extends StatefulWidget {
  const NovoAlimentoPage(this.fotos, {super.key}) : editando = null;

  /// A mesma tela, preenchida, para mudar um alimento que já existe.
  const NovoAlimentoPage.editar(Alimento alimento, {super.key})
    : editando = alimento,
      fotos = const {};

  final FotosCapturadas fotos;
  final Alimento? editando;

  @override
  State<NovoAlimentoPage> createState() => _NovoAlimentoPageState();
}

class _NovoAlimentoPageState extends State<NovoAlimentoPage> {
  final nome = TextEditingController();
  final qtd = TextEditingController(text: '100');
  final carbo = TextEditingController();
  final gordura = TextEditingController();
  final proteina = TextEditingController();
  final kcal = TextEditingController();
  var unidade = Unidade.g;
  (double, double, double)? medidas;
  String? erro;
  Timer? _analise;

  @override
  void initState() {
    super.initState();
    final a = widget.editando;
    if (a != null) {
      nome.text = a.nome;
      qtd.text = numero(a.qtdReferencia, 2);
      carbo.text = numero(a.carbo, 2);
      gordura.text = numero(a.gordura, 2);
      proteina.text = numero(a.proteina, 2);
      kcal.text = numero(a.kcal, 2);
      unidade = a.unidade;
    }
    if (widget.fotos.isEmpty) return;
    _analise = Timer(const Duration(milliseconds: 1200), () {
      setState(() {
        if (widget.fotos.containsKey(FinalidadeFoto.trena)) {
          final s = Random();
          double entre(double a, double b) =>
              ((a + s.nextDouble() * (b - a)) * 10).round() / 10;
          medidas = (entre(8, 20), entre(6, 14), entre(3, 7));
        }
        if (widget.fotos.containsKey(FinalidadeFoto.rotulo)) {
          carbo.text = '12';
          gordura.text = '5';
          proteina.text = '8';
          kcal.text = '125';
        }
      });
    });
  }

  @override
  void dispose() {
    _analise?.cancel();
    for (final c in [nome, qtd, carbo, gordura, proteina, kcal]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    final quantidade = lerNumero(qtd.text) ?? 0;
    final valores = [
      carbo,
      gordura,
      proteina,
      kcal,
    ].map((c) => lerNumero(c.text)).toList();
    final limpo = nome.text.trim();
    String? falha;
    if (limpo.isEmpty || quantidade <= 0 || valores.contains(null)) {
      falha = textos.preenchaAlimento;
    } else if (context.read<AlimentosBloc>().ativos.any(
      (a) =>
          a.id != widget.editando?.id &&
          a.nome.toLowerCase() == limpo.toLowerCase(),
    )) {
      falha = textos.alimentoRepetido;
    }
    if (falha != null) {
      setState(() => erro = falha);
      return;
    }
    final navegador = Navigator.of(context);
    final alimentos = context.read<AlimentosBloc>();
    final refeicoes = context.read<RefeicoesBloc>();
    final antigo = widget.editando;
    final proporcao = antigo == null || antigo.unidade != unidade
        ? 1.0
        : quantidade / antigo.qtdReferencia;
    final altura = antigo?.altura;
    await alimentos.salvar(
      Alimento(
        id: antigo?.id,
        usuarioId: usuarioLocal,
        nome: limpo,
        qtdReferencia: quantidade,
        unidade: unidade,
        carbo: valores[0]!,
        gordura: valores[1]!,
        proteina: valores[2]!,
        kcal: valores[3]!,
        comprimento: medidas?.$1 ?? antigo?.comprimento,
        largura: medidas?.$2 ?? antigo?.largura,
        altura: medidas?.$3 ?? (altura == null ? null : altura * proporcao),
        gPorColherSopa: antigo?.gPorColherSopa,
        fotos: [
          for (final e in widget.fotos.entries)
            for (final b in e.value) Foto(finalidade: e.key, dados: b),
        ],
      ),
    );
    if (antigo != null) await refeicoes.carregar();
    navegador.pop();
  }

  Widget _par(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 8),
      Expanded(child: b),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final m = medidas;
    final campos = <Widget>[
      if (widget.editando case final a?)
        ImagemPrincipal(imagensDe(a.fotos, a.nome)),
      if (m != null)
        Aviso(context.l10n.iaMediu(numero(m.$1), numero(m.$2), numero(m.$3))),
      if (widget.fotos.containsKey(FinalidadeFoto.rotulo))
        Aviso(context.l10n.valoresRotulo),
      if (widget.editando == null && widget.fotos.isNotEmpty)
        Text(context.l10n.confiraValores, style: estiloSub),
      const SizedBox(height: 8),
      Campo(context.l10n.nome, controller: nome),
      Campo(context.l10n.quantidadeReferencia, controller: qtd, numerico: true),
      Rotulo(context.l10n.unidadeDeMedida),
      Alternador<Unidade>(
        destacado: true,
        valor: unidade,
        opcoes: [
          for (final u in Unidade.values)
            OpcaoAlternador(
              u,
              u == Unidade.unidade ? textos.unidadeUn : u.name,
            ),
        ],
        onChanged: (u) => setState(() => unidade = u),
      ),
      _par(
        Campo(context.l10n.carboidratoG, controller: carbo, numerico: true),
        Campo(context.l10n.gorduraG, controller: gordura, numerico: true),
      ),
      _par(
        Campo(context.l10n.proteinaG, controller: proteina, numerico: true),
        Campo(context.l10n.caloriaKcal, controller: kcal, numerico: true),
      ),
      if (erro != null) Aviso(erro!),
      Botao(context.l10n.salvar, onTap: _salvar),
    ];
    if (widget.editando != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: campos,
      );
    }
    return Scaffold(
      body: Tela(
        children: [
          TituloComVoltar(context.l10n.novoAlimento),
          Miniaturas([
            for (final lista in widget.fotos.values)
              for (final b in lista) Imagem.bytes(b),
          ]),
          const SizedBox(height: 10),
          ...campos,
        ],
      ),
    );
  }
}
