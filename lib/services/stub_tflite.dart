// Stub implementation for platforms where TFLite is not available (like web)
class Interpreter {
  Interpreter._();
  static Future<Interpreter> fromAsset(String asset) async {
    throw UnsupportedError('TFLite not available on this platform');
  }

  void run(dynamic input, dynamic output) {}
  void close() {}
}
