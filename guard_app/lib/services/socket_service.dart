import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'package:guard_app/utils/app_logger.dart';


class SocketService {
  static StompClient? _client;
  static bool _connected = false;
  static bool _connecting = false;

  static void connect(Function(String) onMessage) {
    if (_connected || _connecting) {
      return;
    }

    _connecting = true;

    _client = StompClient(
      config: StompConfig.SockJS(
        url: 'https://parkit-v1-production.up.railway.app/ws',

        onConnect: (frame) {
          _connecting = false;
          _connected = true;

          AppLogger.info("Socket connected");

          _client!.subscribe(
            destination: "/topic/dashboard",
            callback: (frame) {
              if (frame.body != null) {
                AppLogger.debug("Realtime: ${frame.body}");
                onMessage(frame.body!);
              }
            },
          );
        },

        onDisconnect: (frame) {
          _connecting = false;
          _connected = false;
          _client = null;

         AppLogger.warning("Socket disconnected"); 
        },

        onWebSocketError: (error) {
          _connecting = false;
          _connected = false;
          _client = null;

          AppLogger.error("WebSocket error", error);
        },
      ),
    );

    _client!.activate();
  }

  static void subscribe(String destination, Function(String) onMessage) {
    AppLogger.info("Subscribing -> $destination");

    _client?.subscribe(
      destination: destination,
      callback: (frame) {
        AppLogger.debug("Received on $destination : ${frame.body}");

        if (frame.body != null) {
          onMessage(frame.body!);
        }
      },
    );
  }

  static void disconnect() {
    _client?.deactivate();

    _client = null;
    _connected = false;
    _connecting = false;
  }
}
