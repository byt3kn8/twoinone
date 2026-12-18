import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'ids.dart';

const _keyName = 'twoinone_device_id_v1';

/// A random id for this phone, made on first run and kept in secure storage.
///
/// It is not the hardware id or IMEI: it only tells "which of the farm's
/// phones made this change" for the audit trail. Reinstalling the app gives
/// a new one.
Future<String> loadOrCreateDeviceId([FlutterSecureStorage storage = const FlutterSecureStorage()]) async {
  final existing = await storage.read(key: _keyName);
  if (existing != null) return existing;
  final id = newId();
  await storage.write(key: _keyName, value: id);
  return id;
}
