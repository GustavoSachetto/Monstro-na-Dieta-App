import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/utensilios_bloc.dart';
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
import '../../domain/entity/utensilio.dart';
import '../../../../core/ui/l10n/l10n.dart';

/// Confere o que veio das fotos: peso da água e nome.
class NovoUtensilioPage extends StatefulWidget {
  const NovoUtensilioPage(this.tipo, this.fotos, {super.key}) : editando = null;

  /// A mesma tela, preenchida, para mudar um utensílio que já existe.
  NovoUtensilioPage.editar(Utensilio utensilio, {super.key})
    : editando = utensilio,
      tipo = utensilio.tipo,
      fotos = const {};

  final TipoUtensilio tipo;
  final FotosCapturadas fotos;
  final Utensilio? editando;

  @override
  State<NovoUtensilioPage> createState() => _NovoUtensilioPageState();
}

class _NovoUtensilioPageState extends State<NovoUtensilioPage> {
  final nome = TextEditingController();
  final agua = TextEditingController();
  (double, double, double)? medidas;

  /// Medidas digitadas, quando não há fotos para medir.
  final comprimento = TextEditingController();
  final largura = TextEditingController();
  final altura = TextEditingController();

  bool get manual => widget.fotos.isEmpty;
  Timer? _analise;
  String? erro;

  @override
  void initState() {
    super.initState();
    final u = widget.editando;
    if (u != null) {
      nome.text = u.nome;
      agua.text = numero(u.capacidadeMl, 2);
      comprimento.text = numero(u.comprimento, 2);
      largura.text = numero(u.largura, 2);
      altura.text = numero(u.altura, 2);
    }
    if (manual) {
      medidas = (0, 0, 0);
      return;
    }
    _analise = Timer(const Duration(milliseconds: 1200), () {
      final sorte = Random();
      double entre(double a, double b) =>
          ((a + sorte.nextDouble() * (b - a)) * 10).round() / 10;
      final colher = widget.tipo == TipoUtensilio.colher;
      setState(() {
        medidas = colher
            ? (entre(12, 21), entre(2.5, 5), entre(1, 3))
            : (entre(8, 20), entre(6, 14), entre(3, 7));
        agua.text = colher ? '15' : '450';
      });
    });
  }

  @override
  void dispose() {
    _analise?.cancel();
    nome.dispose();
    agua.dispose();
    comprimento.dispose();
    largura.dispose();
    altura.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = medidas;
    final campos = <Widget>[
      if (widget.editando case final u?)
        ImagemPrincipal(imagensDe(u.fotos, u.nome)),
      if (m == null)
        Vazio(context.l10n.iaAnalisando)
      else ...[
        if (!manual)
          Aviso(
            context.l10n.iaMediuBalanca(
              numero(m.$1),
              numero(m.$2),
              numero(m.$3),
            ),
          ),
        Campo(
          manual ? context.l10n.capacidadeMl : context.l10n.pesoDaAgua,
          controller: agua,
          numerico: true,
        ),
        if (manual) ...[
          Campo(
            context.l10n.comprimentoCm,
            controller: comprimento,
            numerico: true,
          ),
          Campo(context.l10n.larguraCm, controller: largura, numerico: true),
          Campo(context.l10n.alturaCm, controller: altura, numerico: true),
        ],
        Campo(context.l10n.deUmNome, controller: nome, erro: erro),
        Botao(
          context.l10n.salvar,
          onTap: () async {
            final capacidade = lerNumero(agua.text) ?? 0;
            if (nome.text.trim().isEmpty || capacidade <= 0) {
              setState(() => erro = textos.informeNomeCapacidade);
              return;
            }
            final navegador = Navigator.of(context);
            await context.read<UtensiliosBloc>().salvar(
              Utensilio(
                id: widget.editando?.id,
                usuarioId: usuarioLocal,
                tipo: widget.tipo,
                nome: nome.text.trim(),
                comprimento: manual ? lerNumero(comprimento.text) ?? 0 : m.$1,
                largura: manual ? lerNumero(largura.text) ?? 0 : m.$2,
                altura: manual ? lerNumero(altura.text) ?? 0 : m.$3,
                capacidadeMl: capacidade,
                fotos: [
                  for (final e in widget.fotos.entries)
                    for (final b in e.value) Foto(finalidade: e.key, dados: b),
                ],
              ),
            );
            navegador.pop();
          },
        ),
      ],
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
          TituloComVoltar(
            widget.tipo == TipoUtensilio.colher
                ? context.l10n.novaColher
                : context.l10n.novoRecipiente,
          ),
          Miniaturas([
            for (final lista in widget.fotos.values)
              for (final b in lista) Imagem.bytes(b),
          ]),
          const SizedBox(height: 12),
          ...campos,
        ],
      ),
    );
  }
}
