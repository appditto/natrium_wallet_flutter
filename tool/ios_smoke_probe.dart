import 'dart:async';
import 'dart:convert';
import 'dart:io';

const List<String> probedExtensions = [
  'didSendFirstFrameEvent',
  'didSendFirstFrameRasterizedEvent',
  'debugDumpRenderTree',
  'debugDumpApp',
];

Future<void> main(List<String> args) async {
  final WebSocket socket = await WebSocket.connect(args.single);
  final Map<String, Completer<Map<String, dynamic>>> pending = {};
  int nextId = 0;

  socket.listen((dynamic message) {
    final Map<String, dynamic> response = jsonDecode(message as String);
    pending.remove(response['id'])?.complete(response);
  });

  Future<Map<String, dynamic>> call(String method,
      [Map<String, dynamic> params = const {}]) {
    final String id = '${nextId++}';
    final Completer<Map<String, dynamic>> completer = Completer();
    pending[id] = completer;
    socket.add(jsonEncode(
        {'jsonrpc': '2.0', 'id': id, 'method': method, 'params': params}));
    return completer.future.timeout(const Duration(seconds: 30));
  }

  final Map<String, dynamic> vm = await call('getVM');
  final String isolateId = vm['result']['isolates'][0]['id'];

  for (final String extension in probedExtensions) {
    stdout.writeln('== $extension');
    try {
      final Map<String, dynamic> response =
          await call('ext.flutter.$extension', {'isolateId': isolateId});
      final dynamic result = response['result'] ?? response['error'];
      final dynamic data = result is Map ? result['data'] : null;
      stdout.writeln(data is String ? data : jsonEncode(result));
    } on TimeoutException {
      stdout.writeln('timed out');
    }
  }

  await socket.close();
}
