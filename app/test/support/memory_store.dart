import 'package:kniffex/src/session.dart';

class MemoryStore implements SessionStore {
  String? data;

  @override
  Future<String?> read() async => data;

  @override
  Future<void> write(String value) async => data = value;
}
