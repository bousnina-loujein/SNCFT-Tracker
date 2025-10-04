class Env {
  /// Android emulator -> your PC's localhost
  /// For a physical device on the same Wi-Fi, replace with your PC IP (e.g. 192.168.1.50).
  static const String _host = String.fromEnvironment('HOST', defaultValue: '10.0.2.2');

  /// MUST include the `/api` prefix (matches your Nest global prefix).
  static const String apiBase = 'http://$_host:4000/api';

  /// Socket.IO base (no `/api` here).
  static const String socketBase = 'http://$_host:4000';

  /// Toggle extra logging for debugging
  static const bool debug = bool.fromEnvironment('DEBUG', defaultValue: true);
}