import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;

/// Single app-wide WebSocket connection, authenticated with the same JWT
/// access token used for REST calls (sent in the `auth.token` handshake
/// field — see backend RealtimeGateway).
///
/// Call [connect] once a session exists (after login, or on app startup if
/// a token is already stored) and [disconnect] on logout. Feature cubits
/// register listeners via [on]/[off]; handlers are remembered and re-applied
/// automatically if the underlying socket is ever recreated (e.g. on
/// reconnect after a token refresh), so cubits can subscribe in their
/// constructor regardless of whether a connection exists yet.
class SocketService {
  SocketService({String? baseUrl, FlutterSecureStorage? storage})
      : _baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://10.0.2.2:3003/api',
            ),
        _storage = storage ?? const FlutterSecureStorage();

  final String _baseUrl;
  final FlutterSecureStorage _storage;
  socket_io.Socket? _socket;
  final Map<String, List<void Function(dynamic)>> _handlers = {};

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    final token = await _storage.read(key: 'access_token');
    if (token == null) return;

    disconnect();

    final origin = _baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    final socket = socket_io.io(
      origin,
      socket_io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .build(),
    );

    for (final entry in _handlers.entries) {
      for (final handler in entry.value) {
        socket.on(entry.key, handler);
      }
    }

    _socket = socket;
    socket.connect();
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void on(String event, void Function(dynamic) handler) {
    _handlers.putIfAbsent(event, () => []).add(handler);
    _socket?.on(event, handler);
  }

  void off(String event, void Function(dynamic) handler) {
    _handlers[event]?.remove(handler);
    _socket?.off(event, handler);
  }
}
