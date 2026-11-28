import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/captura/captura_page.dart';
import '../../../core/di/injector.dart';
import '../../../core/domain/foto.dart';
import '../../../core/domain/usuario_local.dart';
import '../../../core/utils/texto.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/imagens.dart';
import '../domain/alimento.dart';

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
    // leitura do rótulo e medição simuladas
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
    final deps = Deps.of(context);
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
      falha = 'Preencha nome, quantidade e valores nutricionais.';
    } else if (deps.alimentos.ativos.any(
      (a) =>
          a.id != widget.editando?.id &&
          a.nome.toLowerCase() == limpo.toLowerCase(),
    )) {
      falha = 'Já existe um alimento com esse nome.';
    }
    if (falha != null) {
      setState(() => erro = falha);
      return;
    }
    final navegador = Navigator.of(context);
    final antigo = widget.editando;
    // a altura acompanha a porção, para o volume por grama não mudar
    final proporcao = antigo == null || antigo.unidade != unidade
        ? 1.0
        : quantidade / antigo.qtdReferencia;
    final altura = antigo?.altura;
    await deps.alimentos.salvar(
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
    // as refeições podem ter perdido quantidades escolhidas
    if (antigo != null) await deps.refeicoes.carregar();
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
        Aviso(
          'IA mediu: ${numero(m.$1)} × ${numero(m.$2)} × ${numero(m.$3)} cm (valores fictícios nesta POC).',
        ),
      if (widget.fotos.containsKey(FinalidadeFoto.rotulo))
        const Aviso(
          'Valores do rótulo: exemplo fixo nesta POC, não vêm da sua foto.',
        ),
      if (widget.editando == null && widget.fotos.isNotEmpty)
        const Text(
          'Confira os valores (sem rótulo, preencha à mão)',
          style: estiloSub,
        ),
      const SizedBox(height: 8),
      Campo('Nome', controller: nome),
      Campo('Quantidade de referência', controller: qtd, numerico: true),
      const Rotulo('Unidade de medida'),
      Alternador<Unidade>(
        destacado: true,
        valor: unidade,
        opcoes: [for (final u in Unidade.values) OpcaoAlternador(u, u.name)],
        onChanged: (u) => setState(() => unidade = u),
      ),
      _par(
        Campo('Carboidrato (g)', controller: carbo, numerico: true),
        Campo('Gordura (g)', controller: gordura, numerico: true),
      ),
      _par(
        Campo('Proteína (g)', controller: proteina, numerico: true),
        Campo('Caloria (kcal)', controller: kcal, numerico: true),
      ),
      if (erro != null) Aviso(erro!),
      Botao('Salvar', onTap: _salvar),
    ];
    // editando, é o conteúdo de um painel que já tem título e fechar
    if (widget.editando != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: campos,
      );
    }
    return Scaffold(
      body: Tela(
        children: [
          TituloComVoltar('Novo alimento'),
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
