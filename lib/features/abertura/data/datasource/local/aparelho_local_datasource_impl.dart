import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'aparelho_local_datasource.dart';

@LazySingleton(as: AparelhoLocalDataSource, env: [Environment.prod])
class AparelhoLocalDataSourceImpl implements AparelhoLocalDataSource {
  @override
  Stream<void> get mudancasDeRede => Connectivity().onConnectivityChanged;

  @override
  Future<(int?, int?)> memoria() async {
    if (kIsWeb) return (null, null);
    try {
      final info = DeviceInfoPlugin();
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final a = await info.androidInfo;
          return (a.physicalRamSize, a.freeDiskSize ~/ (1024 * 1024));
        case TargetPlatform.iOS:
          final i = await info.iosInfo;
          return (i.physicalRamSize, i.freeDiskSize ~/ (1024 * 1024));
        default:
          return (null, null);
      }
    } catch (_) {
      return (null, null);
    }
  }
}
