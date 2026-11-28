import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A new UUIDv7. v7 ids start with a timestamp, so they sort by creation
/// time and index well, and the phone can make them with no signal.
String newId() => _uuid.v7();
