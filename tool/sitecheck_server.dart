/// A SiteCheck server for Chapter 23, written with dart:io only.
///
///     dart run tool/sitecheck_server.dart          # listens on port 8080
///
/// Routes (all but /session need `Authorization: Bearer <token>`):
///   POST  /session            {"email", "password"} -> {"token"}; 401
///   GET   /inspections        the inspector's inspections
///   PATCH /inspections/{id}   {"status": "submitted", "items": [...]}
///
/// Any email works; the password is "inspect".
library;

import 'dart:convert';
import 'dart:io';

import 'package:fcr_code/ch23/data/sample_data.dart';
import 'package:fcr_code/ch23/domain/inspection.dart';

class SiteCheckServer {
  SiteCheckServer._(this._http);

  final HttpServer _http;
  final _tokens = <String>{};
  final inspections = {for (final i in sampleInspections()) i.id: i};

  /// How many reports arrived, including repeats of the same one.
  int reportsReceived = 0;

  int get port => _http.port;

  /// Port 0 picks a free port, which tests use.
  static Future<SiteCheckServer> start({int port = 8080}) async {
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    final server = SiteCheckServer._(http);
    http.listen(server._handle);
    return server;
  }

  Future<void> close() => _http.close(force: true);

  /// Makes every token invalid, as if all sessions expired.
  void expireSessions() => _tokens.clear();

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    try {
      final segments = request.uri.pathSegments;
      final body = await utf8.decoder.bind(request).join();
      switch ((request.method, segments)) {
        case ('POST', ['session']):
          _signIn(response, body);
        case _ when !_authorized(request):
          response.statusCode = HttpStatus.unauthorized;
        case ('GET', ['inspections']):
          _json(response, [for (final i in inspections.values) i.toJson()]);
        case ('PATCH', ['inspections', final id]):
          _report(response, id, body);
        default:
          response.statusCode = HttpStatus.notFound;
      }
    } on FormatException {
      response.statusCode = HttpStatus.badRequest;
    }
    await response.close();
  }

  void _signIn(HttpResponse response, String body) {
    final json = jsonDecode(body);
    if (json case {'email': String _, 'password': 'inspect'}) {
      final token = 'token-${DateTime.now().microsecondsSinceEpoch}';
      _tokens.add(token);
      _json(response, {'token': token});
    } else {
      response.statusCode = HttpStatus.unauthorized;
    }
  }

  bool _authorized(HttpRequest request) {
    final header = request.headers.value(HttpHeaders.authorizationHeader);
    return header != null &&
        header.startsWith('Bearer ') &&
        _tokens.contains(header.substring(7));
  }

  /// Stores the answers. Sending the same report again changes nothing,
  /// so clients may safely retry.
  void _report(HttpResponse response, String id, String body) {
    final inspection = inspections[id];
    final json = jsonDecode(body);
    if (inspection == null) {
      response.statusCode = HttpStatus.notFound;
    } else if (json case {'items': final List<Object?> items}) {
      reportsReceived++;
      inspections[id] = inspection.copyWith(
        status: InspectionStatus.submitted,
        items: [
          for (final item in items)
            ChecklistItem.fromJson(item as Map<String, Object?>),
        ],
      );
      response.statusCode = HttpStatus.noContent;
    } else {
      response.statusCode = HttpStatus.badRequest;
    }
  }

  static void _json(HttpResponse response, Object json) {
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(json));
  }
}

Future<void> main(List<String> args) async {
  final port = args.isEmpty ? 8080 : int.parse(args.first);
  final server = await SiteCheckServer.start(port: port);
  stdout.writeln('SiteCheck server on http://localhost:${server.port}');
}
