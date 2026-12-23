import 'dart:convert';
import 'dart:io';

// #docregion tcp
/// Sends one line of text over a raw TCP socket and returns the first
/// line the server answers with. Real protocols (a printer, a
/// barcode scanner) define their own framing; here it is "one line".
Future<String> sendLine(
  String host,
  int port,
  String line, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final socket = await Socket.connect(host, port, timeout: timeout);
  try {
    socket.write('$line\n');
    await socket.flush();
    return await utf8.decoder
        .bind(socket) // bytes to text
        .transform(const LineSplitter()) // text to lines
        .first
        .timeout(timeout);
  } finally {
    socket.destroy();
  }
}
// #enddocregion tcp
