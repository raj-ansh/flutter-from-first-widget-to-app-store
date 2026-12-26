import 'package:flutter/foundation.dart';

import '../../ch15/data/result.dart';
import '../../ch16/api_exception.dart';
import '../data/auth_controller.dart';
import '../data/inspection_repository.dart';
import '../domain/inspection.dart';

// #docregion view-model
/// The state of the inspections screen. Like Chapter 15's view model,
/// it knows the repository, never the widgets.
class InspectionsViewModel extends ChangeNotifier {
  InspectionsViewModel(this._repository, this._auth);

  final InspectionRepository _repository;
  final AuthController _auth;

  List<Inspection> inspections = const [];
  bool loading = false;
  bool offline = false;
  int waiting = 0;
  Exception? error; // set when nothing can be shown
  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    final result = await _repository.load();
    if (_disposed) return;
    switch (result) {
      case Ok(value: final snapshot):
        inspections = snapshot.inspections;
        offline = snapshot.offline;
        waiting = snapshot.waiting;
        error = null;
      case Err(error: HttpStatusException(statusCode: 401)):
        await _auth.sessionExpired(); // the router shows sign-in
        return;
      case Err(:final error):
        this.error = error;
    }
    loading = false;
    notifyListeners();
  }

  /// Shows the device copy again, after the checklist screen changed it.
  void showSaved() {
    inspections = [for (final i in inspections) _repository.find(i.id) ?? i];
    waiting = _repository.waitingCount;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
// #enddocregion view-model
