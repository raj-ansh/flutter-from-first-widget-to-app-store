import '../../ch15/data/result.dart';
import '../../ch16/api_exception.dart';
import '../domain/inspection.dart';
import 'inspection_store.dart';
import 'sitecheck_api.dart';

/// The inspections to show, whether they came from the device because
/// the server could not be reached, and how many reports wait to be sent.
typedef Snapshot = ({List<Inspection> inspections, bool offline, int waiting});

/// The single source of truth for inspections. Every change is saved on
/// the device first; the server is told when it can be reached.
class InspectionRepository {
  InspectionRepository(this._api, this._store);

  final SiteCheckApi _api;
  final InspectionStore _store;

  LocalData _data = (inspections: const [], outbox: const {});
  Future<void>? _reading;
  Future<int>? _syncing;

  /// Reads the device copy once, the first time anything needs it.
  Future<void> _ready() => _reading ??= _store.read().then((d) => _data = d);

  Inspection? find(String id) {
    for (final inspection in _data.inspections) {
      if (inspection.id == id) return inspection;
    }
    return null;
  }

  // #docregion load
  /// Sends waiting reports, then fetches the server's list and merges
  /// it with the work on the device. Offline, the device copy is used.
  Future<Result<Snapshot>> load() async {
    await _ready();
    try {
      await sync();
      final remote = await _api.fetchInspections();
      await _write(_merge(remote), _data.outbox);
      return Ok(_snapshot(offline: false));
    } on ApiException catch (e) {
      if (!isOffline(e) || _data.inspections.isEmpty) return Err(e);
      return Ok(_snapshot(offline: true));
    }
  }

  /// Answers on the device win over the server's copy, unless the server
  /// says the inspection was already submitted (from another device).
  List<Inspection> _merge(List<Inspection> remote) {
    final local = {for (final i in _data.inspections) i.id: i};
    final remoteIds = {for (final i in remote) i.id};
    return [
      for (final theirs in remote)
        switch (local[theirs.id]) {
          final mine?
              when mine.status != InspectionStatus.assigned &&
                  theirs.status != InspectionStatus.submitted =>
            mine,
          _ => theirs,
        },
      // Never drop a report that has not been sent yet.
      for (final id in _data.outbox)
        if (!remoteIds.contains(id) && local[id] != null) local[id]!,
    ];
  }
  // #enddocregion load

  // #docregion save
  /// Saves answers on the device only. Called after every change, so
  /// nothing is lost if the app is closed or the battery dies.
  Future<void> save(Inspection inspection) async {
    await _ready();
    await _write(_replace(inspection), _data.outbox);
  }

  /// Marks the inspection as waiting and puts it in the outbox, both
  /// saved on the device, then tries to send it. Returns the inspection
  /// as stored afterwards: submitted, or still waiting when offline.
  Future<Inspection> submit(Inspection inspection) async {
    if (inspection.problems().isNotEmpty) {
      throw ArgumentError.value(inspection.id, 'inspection', 'unfinished');
    }
    await _ready();
    final waiting = inspection.copyWith(status: InspectionStatus.waiting);
    await _write(_replace(waiting), {..._data.outbox, inspection.id});
    await sync();
    return find(inspection.id)!;
  }
  // #enddocregion save

  // #docregion sync
  /// Sends waiting reports, oldest first, and returns how many are still
  /// waiting. Stops at the first failure: the rest wait for the next try.
  /// Two callers at the same time share one run, so no report is sent
  /// twice by this device.
  Future<int> sync() => _syncing ??= _sendOutbox().whenComplete(() {
    _syncing = null;
  });

  Future<int> _sendOutbox() async {
    await _ready();
    for (final id in [..._data.outbox]) {
      final inspection = find(id);
      if (inspection != null) {
        try {
          await _api.submit(inspection);
        } on ApiException {
          break;
        }
        final sent = inspection.copyWith(status: InspectionStatus.submitted);
        await _write(_replace(sent), _data.outbox.difference({id}));
      } else {
        await _write(_data.inspections, _data.outbox.difference({id}));
      }
    }
    return _data.outbox.length;
  }
  // #enddocregion sync

  int get waitingCount => _data.outbox.length;

  /// Forgets everything on the device, for signing out.
  Future<void> clear() async {
    await _ready();
    _data = (inspections: const [], outbox: const {});
    await _queue(_store.clear);
  }

  Snapshot _snapshot({required bool offline}) => (
    inspections: _data.inspections,
    offline: offline,
    waiting: _data.outbox.length,
  );

  List<Inspection> _replace(Inspection updated) => [
    for (final i in _data.inspections) i.id == updated.id ? updated : i,
  ];

  // #docregion write
  Future<void> _lastWrite = Future.value();

  /// Changes memory at once, so the next change starts from this one,
  /// and queues the file write. Writes run one at a time, in order: two
  /// at once could finish in the wrong order, and would share
  /// JsonFileStore's temporary file.
  Future<void> _write(List<Inspection> inspections, Set<String> outbox) {
    final data = (inspections: inspections, outbox: outbox);
    _data = data;
    return _queue(() => _store.write(data));
  }

  Future<void> _queue(Future<void> Function() write) {
    final done = _lastWrite.then((_) => write());
    _lastWrite = done.then((_) {}, onError: (Object _) {}); // keep going
    return done; // the caller still sees its own error
  }
  // #enddocregion write
}

// #docregion offline
/// Whether an error means "the server cannot be reached right now",
/// when working from the device copy makes sense.
bool isOffline(ApiException e) => switch (e) {
  NetworkException() || ApiTimeoutException() => true,
  HttpStatusException(:final statusCode) => statusCode >= 500,
  BadResponseException() => false,
};
// #enddocregion offline
