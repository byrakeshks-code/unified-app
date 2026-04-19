import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../constants/api_constants.dart';
import '../storage/local_store.dart';

/// Performs the first-launch anonymous device registration described in the
/// plan (Section 6). Must be called before any authenticated API calls.
class DeviceBootstrap {
  DeviceBootstrap(this._store);

  final LocalStore _store;

  Future<({String uuid, String token})> ensureRegistered() async {
    var uuid = _store.deviceUuid;
    final token = _store.deviceToken;
    if (uuid != null && token != null && token.isNotEmpty) {
      return (uuid: uuid, token: token);
    }

    uuid ??= const Uuid().v4();
    await _store.setDeviceUuid(uuid);

    final info = await _gatherInfo(uuid);

    final dio = Dio(BaseOptions(
      baseUrl: '${ApiConstants.baseUrl}${ApiConstants.prefix}',
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      responseType: ResponseType.json,
    ));

    final response = await dio.post<Map<String, dynamic>>('/devices', data: info);
    final newToken = (response.data?['token'] as String?) ?? '';
    await _store.setDeviceToken(newToken);
    return (uuid: uuid, token: newToken);
  }

  Future<Map<String, dynamic>> _gatherInfo(String uuid) async {
    final pkg = await PackageInfo.fromPlatform();
    final plugin = DeviceInfoPlugin();
    String platform = 'android';
    String os = 'unknown';
    String model = 'unknown';

    if (Platform.isAndroid) {
      final a = await plugin.androidInfo;
      os = 'Android ${a.version.release}';
      model = '${a.manufacturer} ${a.model}';
    } else if (Platform.isIOS) {
      platform = 'ios';
      final i = await plugin.iosInfo;
      os = '${i.systemName} ${i.systemVersion}';
      model = i.utsname.machine;
    }

    return {
      'device_uuid': uuid,
      'platform': platform,
      'os_version': os,
      'app_version': pkg.version,
      'model': model,
      'locale': Platform.localeName,
    };
  }
}
