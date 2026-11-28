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
import '../domain/utensilio.dart';

/// Confere o que veio das fotos: peso da água e nome.
class NovoUtensilioPage extends StatefulWidget {
  const NovoUtensilioPage(this.tipo, this.fotos, {super.key});
  final TipoUtensilio tipo;
  final FotosCapturadas fotos;

  @override
  State<NovoUtensilioPage> createState() => _NovoUtensilioPageState();
}

class _NovoUtensilioPageState extends State<NovoUtensilioPage> {
  final nome = TextEditingController();
  final agua = TextEditingController();
  (double, double, double)? medidas;
  late final Timer _analise;
  String? erro;

  @override
  void initState() {
    super.initState();
    // "visão computacional" simulada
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
    _analise.cancel();
    nome.dispose();
    agua.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imagens = [
      for (final lista in widget.fotos.values)
        for (final b in lista) Imagem.bytes(b),
    ];
    final m = medidas;
    return Scaffold(
      body: Tela(
        children: [
          const BotaoVoltar(),
          Titulo(
            widget.tipo == TipoUtensilio.colher
                ? 'Nova colher'
                : 'Novo recipiente',
          ),
          Miniaturas(imagens),
          const SizedBox(height: 12),
          if (m == null)
            const Vazio('IA analisando as fotos...')
          else ...[
            Aviso(
              'IA mediu: ${numero(m.$1)} × ${numero(m.$2)} × ${numero(m.$3)} cm (valores fictícios nesta POC). '
              'Peso lido na balança: exemplo fixo, confira abaixo.',
            ),
            Campo(
              'Peso da água na balança (g)',
              controller: agua,
              numerico: true,
            ),
            Campo('Dê um nome', controller: nome, erro: erro),
            Botao(
              'Salvar',
              onTap: () async {
                final capacidade = lerNumero(agua.text) ?? 0;
                if (nome.text.trim().isEmpty || capacidade <= 0) {
                  setState(() => erro = 'Informe o nome e o peso da água.');
                  return;
                }
                final navegador = Navigator.of(context);
                await Deps.of(context).utensilios.salvar(
                  Utensilio(
                    usuarioId: usuarioLocal,
                    tipo: widget.tipo,
                    nome: nome.text.trim(),
                    comprimento: m.$1,
                    largura: m.$2,
                    altura: m.$3,
                    capacidadeMl: capacidade,
                    fotos: [
                      for (final e in widget.fotos.entries)
                        for (final b in e.value)
                          Foto(finalidade: e.key, dados: b),
                    ],
                  ),
                );
                navegador.pop();
              },
            ),
          ],
        ],
      ),
    );
  }
}
