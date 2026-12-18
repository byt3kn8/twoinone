import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database.dart';

const _keyName = 'twoinone_db_key_v1';

/// Gets the database key from the Android Keystore (via secure storage),
/// making a new random 256-bit key on first run.
///
/// The key never leaves the phone and is never logged.
Future<String> loadOrCreateDatabaseKey([FlutterSecureStorage storage = const FlutterSecureStorage()]) async {
  final existing = await storage.read(key: _keyName);
  if (existing != null) return existing;

  final rng = Random.secure();
  final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  await storage.write(key: _keyName, value: hex);
  return hex;
}

/// Opens the encrypted farm database on the phone.
///
/// The file lives in app-private storage, and the database work runs on a
/// background isolate so the screen never freezes.
Future<AppDatabase> openAppDatabase() async {
  final key = await loadOrCreateDatabaseKey();
  final dir = await getApplicationSupportDirectory();
  final file = File(p.join(dir.path, 'twoinone.db'));

  final executor = NativeDatabase.createInBackground(
    file,
    setup: (db) => applyEncryptionKey(db, key),
  );
  return AppDatabase(executor);
}
