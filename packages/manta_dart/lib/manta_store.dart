import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:decimal/decimal.dart';
import 'package:logging/logging.dart';
import 'package:mqtt_client/mqtt_client.dart' as mqtt;
import 'package:uuid/uuid.dart';

import 'package:manta_dart/messages.dart';

String generate_session_id() {
  return Uuid().v4();
}

final Logger logger = new Logger('MantaStore');

const RECONNECT_INTERVAL = 3;

class MantaStore {
  String? session_id;
  mqtt.MqttClient client;
  final String application_id;
  final String? application_token;
  Stream<AckMessage>? acks_stream;
  StreamQueue<AckMessage>? acks;

  MantaStore(
      {required this.application_id,
      this.application_token,
      String host = "localhost",
      mqtt.MqttClient? mqtt_client})
      : client = mqtt_client ?? mqtt.MqttClient(host, generate_session_id()) {
    //client.logging(true);
    client.keepAlivePeriod = 20;
    client.onDisconnected = onDisconnected;
  }

  Future<void> reconnect() async {
    logger.info('Waiting $RECONNECT_INTERVAL seconds');
    sleep(Duration(seconds: RECONNECT_INTERVAL));
    logger.info('Reconnecting');
    await connect();
  }

  void onDisconnected() {
    logger.info("Client disconnection");
    reconnect();
  }

  Future<void> waitForConnection() async {
    if (client.connectionStatus?.state == mqtt.MqttConnectionState.connected) {
      return;
    } else if (client.connectionStatus?.state == mqtt.MqttConnectionState.connecting) {
      while (client.connectionStatus?.state != mqtt.MqttConnectionState.connected) {
        await Future.delayed(Duration(milliseconds: 100));
      }
    }
  }

  Future<void> connect() async {
    if (client.connectionStatus?.state == mqtt.MqttConnectionState.connected) return;
    if (client.connectionStatus?.state == mqtt.MqttConnectionState.connecting) {
      await waitForConnection();
      return;
    }

    try {
      await client.connect(application_id, application_token);
      logger.info('Connected');
    } catch (e) {
      logger.warning("Client exception - $e");
      await reconnect();
    }

    // Connect acks_stream

    final stream = client.updates!.where((c) {
      final tokens = c[0].topic.split('/');
      return tokens[0] == 'acks';
    }).map((List<mqtt.MqttReceivedMessage> c) {
      final mqtt.MqttPublishMessage recMess = c[0].payload as mqtt.MqttPublishMessage;
      final json_data =
          mqtt.MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
        return AckMessage.fromJson(json.decode(json_data));
    });

    acks_stream = stream;
    acks = StreamQueue<AckMessage>(stream);
  }

  Future<AckMessage> merchant_order_request(
      {required Decimal amount,
      required String fiat,
      String? crypto}) async {
    await connect();

    final sessionId = generate_session_id();
    session_id = sessionId;

    final request = MerchantOrderRequestMessage(
        amount: amount,
        session_id: sessionId,
        fiat_currency: fiat,
        crypto_currency: crypto);

    client.subscribe("acks/$session_id", mqtt.MqttQos.atLeastOnce);

    final mqtt.MqttClientPayloadBuilder builder = new mqtt.MqttClientPayloadBuilder();
    builder.addString(json.encode(request));

    client.publishMessage("merchant_order_request/$application_id",
        mqtt.MqttQos.atLeastOnce, builder.payload!);

    logger.info("Publishing merchant_order_request for session $session_id");

    final queue = acks;
    if (queue == null) throw StateError('MantaStore is not connected');
    final ack = await queue.next.timeout(Duration(seconds: 2));

    if (ack.status != 'new') {
      throw Exception("Invalid ack message");
    }

    return ack;
  }

  merchant_order_cancel() {
    logger.info("Publishing merchant_order_cancel for session $session_id");

    final mqtt.MqttClientPayloadBuilder builder = new mqtt.MqttClientPayloadBuilder();
    builder.addString('');

    client.publishMessage(
        "merchant_order_cancel/$session_id", mqtt.MqttQos.atLeastOnce, builder.payload!);
  }
}

void main() async {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((LogRecord rec) {
    print('${rec.level.name}: ${rec.time}: ${rec.message}');
  });

  final store = MantaStore(application_id: 'test', host: 'localhost');
  await store.connect();
}
