import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

// #docregion store
/// Keeps one JSON document in a file, such as an unsent order draft.
class JsonFileStore {
  JsonFileStore(
    this.fileName, {
    this.directory = getApplicationSupportDirectory, // tests pass a temp dir
  });

  final String fileName;
  final Future<Directory> Function() directory;

  Future<File> _file() async {
    final dir = await directory();
    return File('${dir.path}/$fileName');
  }

  /// The saved document, or null if there is none or it is unreadable.
  Future<Map<String, Object?>?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString());
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null; // damaged file: start again rather than crash
    }
  }

  /// Writes to a temporary file first, then renames it. A crash or a full
  /// disk during the write leaves the previous version intact.
  Future<void> write(Map<String, Object?> json) async {
    final file = await _file();
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(json), flush: true);
    await temp.rename(file.path); // replaces the old file in one step
  }

  Future<void> delete() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }
}
// #enddocregion store
