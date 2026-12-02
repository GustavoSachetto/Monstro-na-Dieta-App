import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as fusos;
import 'package:timezone/timezone.dart' as tz;

import '../domain/lembretes.dart';
import '../../../core/l10n/l10n.dart';

/// Notificações do próprio aparelho (Android e iOS), sem servidor.
class NotificadorLocal implements Notificador {
  final _plugin = FlutterLocalNotificationsPlugin();
  var _pronto = false;

  bool get _suportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _preparar() async {
    if (_pronto) return;
    fusos.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notificacao'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    // o Android 13+ e o iOS perguntam ao usuário
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true);
    _pronto = true;
  }

  /// Próxima ocorrência do horário do aparelho. Vai em UTC, o que vale para
  /// onde não há horário de verão, como o Brasil.
  tz.TZDateTime _proxima(Lembrete l) {
    final agora = DateTime.now();
    var quando = DateTime(agora.year, agora.month, agora.day, l.hora, l.minuto);
    if (!quando.isAfter(agora)) quando = quando.add(const Duration(days: 1));
    return tz.TZDateTime.from(quando, tz.UTC);
  }

  @override
  Future<void> agendar(List<Lembrete> lembretes) async {
    if (!_suportado) return;
    await _preparar();
    await _plugin.cancelAll();
    for (final l in lembretes) {
      await _plugin.zonedSchedule(
        id: l.id,
        title: l.titulo,
        body: l.texto,
        scheduledDate: _proxima(l),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'refeicoes',
            textos.canalLembretes,
            channelDescription: textos.canalLembretesDescricao,
            importance: Importance.high,
            priority: Priority.high,
            color: const Color(0xFFE5533D),
            // a fala inteira aparece ao expandir
            styleInformation: BigTextStyleInformation(l.texto),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        // pode atrasar alguns minutos, mas dispensa permissão de alarme exato
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  @override
  Future<void> cancelar() async {
    if (!_suportado) return;
    await _preparar();
    await _plugin.cancelAll();
  }
}
