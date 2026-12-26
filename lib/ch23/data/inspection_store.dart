import '../../ch17/json_file_store.dart';
import '../domain/inspection.dart';

// #docregion store
/// What SiteCheck keeps on the device: the inspections, with their
/// unsent answers, and the IDs of reports waiting to be sent (the outbox).
typedef LocalData = ({List<Inspection> inspections, Set<String> outbox});

/// Saves [LocalData] in one JSON file with Chapter 17's [JsonFileStore],
/// which writes a temporary file and renames it, so a crash during a
/// save never leaves half a file.
class InspectionStore {
  InspectionStore(this._file);

  final JsonFileStore _file;

  Future<LocalData> read() async {
    final json = await _file.read();
    if (json == null) return (inspections: <Inspection>[], outbox: <String>{});
    return (
      inspections: [
        for (final item in json['inspections'] as List<Object?>)
          Inspection.fromJson(item as Map<String, Object?>),
      ],
      outbox: {...(json['outbox'] as List<Object?>).cast<String>()},
    );
  }

  Future<void> write(LocalData data) => _file.write({
    'inspections': [for (final i in data.inspections) i.toJson()],
    'outbox': [...data.outbox],
  });

  Future<void> clear() => _file.delete();
}
// #enddocregion store
