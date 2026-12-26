import 'package:flutter/foundation.dart';

import '../data/inspection_repository.dart';
import '../domain/inspection.dart';

// #docregion outcome
/// What happened when the inspector pressed Submit.
sealed class SubmitOutcome {
  const SubmitOutcome();
}

/// Not finished: the screen now shows what is missing.
final class Incomplete extends SubmitOutcome {
  const Incomplete(this.problems);
  final List<SubmitProblem> problems;
}

/// The server has the report.
final class Sent extends SubmitOutcome {
  const Sent();
}

/// Saved on the device; it will be sent when the server can be reached.
final class Queued extends SubmitOutcome {
  const Queued();
}
// #enddocregion outcome

// #docregion view-model
/// The state of one checklist while the inspector fills it in. Every
/// answer is saved on the device at once.
class ChecklistViewModel extends ChangeNotifier {
  ChecklistViewModel(this._repository, String id)
    : _inspection = _repository.find(id);

  final InspectionRepository _repository;
  Inspection? _inspection; // null: not on this device (a stale link)

  Inspection? get inspection => _inspection;
  bool submitting = false;
  bool showProblems = false; // after the first unsuccessful Submit
  bool saveFailed = false;
  bool _disposed = false;

  void answer(String itemId, ItemResult result) =>
      _update(_inspection!.answer(itemId, result: result));

  void note(String itemId, String note) =>
      _update(_inspection!.answer(itemId, note: note));

  void _update(Inspection changed) {
    _inspection = changed;
    notifyListeners();
    _repository
        .save(changed)
        .then(
          (_) => _setSaveFailed(false),
          onError: (Object _) => _setSaveFailed(true),
        );
  }

  Future<SubmitOutcome> submit() async {
    final problems = _inspection!.problems();
    if (problems.isNotEmpty) {
      showProblems = true;
      notifyListeners();
      return Incomplete(problems);
    }
    submitting = true;
    notifyListeners();
    final stored = await _repository.submit(_inspection!);
    if (!_disposed) {
      _inspection = stored;
      submitting = false;
      notifyListeners();
    }
    return stored.status == InspectionStatus.submitted
        ? const Sent()
        : const Queued();
  }

  void _setSaveFailed(bool value) {
    if (_disposed || saveFailed == value) return;
    saveFailed = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true; // a save may finish after the screen has closed
    super.dispose();
  }
}
// #enddocregion view-model
