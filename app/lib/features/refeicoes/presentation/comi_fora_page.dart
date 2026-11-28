import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/comuns.dart';
import '../../../core/widgets/imagens.dart';
import '../domain/prato_estimado.dart';
import '../domain/refeicao.dart';

/// Estimativa do prato fotografado, que substitui a refeição planejada.
class ComiForaPage extends StatefulWidget {
  const ComiForaPage(this.refeicao, this.foto, {super.key});
  final Refeicao refeicao;
  final Uint8List foto;

  @override
  State<ComiForaPage> createState() => _ComiForaPageState();
}

class _ComiForaPageState extends State<ComiForaPage> {
  final prato = PratoEstimado.exemplo();
  final peso = TextEditingController();
  var analisando = true;
  late final Timer _analise;

  @override
  void initState() {
    super.initState();
    _analise = Timer(
      const Duration(milliseconds: 1500),
      () => setState(() => analisando = false),
    );
  }

  @override
  void dispose() {
    _analise.cancel();
    peso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = prato.total;
    return Scaffold(
      body: Tela(
        children: [
          const BotaoVoltar(),
          Titulo('${widget.refeicao.nome} fora de casa'),
          GestureDetector(
            onTap: () => abrirVisor(context, [Imagem.bytes(widget.foto)]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(widget.foto, height: 220, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 12),
          if (analisando)
            const Vazio('Estimando o prato usando sua mão como referência...')
          else ...[
            const Aviso(
              'Exemplo da POC: estes itens não são lidos da sua foto. Ajuste as quantidades.',
            ),
            const Rotulo('Peso total do prato (g)'),
            TextField(
              controller: peso,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              decoration: InputDecoration(
                hintText: 'Estimado: ${prato.pesoTotal}',
                helperText:
                    'Só a comida, sem o prato, como na balança do por quilo.',
              ),
              onChanged: (v) =>
                  setState(() => prato.informarPeso(int.tryParse(v) ?? 0)),
            ),
            const SizedBox(height: 8),
            for (final item in prato.itens)
              Opacity(
                opacity: item.quantidade == 0 ? .45 : 1,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.nome),
                          Text(
                            '${item.macros.kcal.round()} kcal',
                            style: estiloSub,
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Menos ${item.nome}',
                      onPressed: () => setState(() => prato.ajustar(item, -10)),
                      icon: const Text('−', style: TextStyle(fontSize: 18)),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '${item.quantidade} g',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Mais ${item.nome}',
                      onPressed: () => setState(() => prato.ajustar(item, 10)),
                      icon: const Text('+', style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${total.kcal.round()} kcal',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Cores.verde,
                      ),
                    ),
                  ),
                  Text(
                    'P ${total.proteina.round()} g · C ${total.carbo.round()} g · G ${total.gordura.round()} g',
                    style: estiloSub,
                  ),
                ],
              ),
            ),
            Botao(
              'Substituir ${widget.refeicao.nome}',
              onTap: () async {
                final navegador = Navigator.of(context);
                await Deps.of(context).refeicoes
                    .substituir(widget.refeicao, prato, widget.foto);
                navegador.pop();
              },
            ),
          ],
        ],
      ),
    );
  }
}
