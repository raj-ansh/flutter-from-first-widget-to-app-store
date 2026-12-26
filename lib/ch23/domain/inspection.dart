import 'package:equatable/equatable.dart';

// #docregion item
/// The inspector's answer to one checklist question.
enum ItemResult { pass, fail, notApplicable }

/// One question on a checklist, with the answer once there is one.
final class ChecklistItem extends Equatable {
  const ChecklistItem({
    required this.id,
    required this.question,
    this.result,
    this.note = '',
  });

  final String id;
  final String question;
  final ItemResult? result; // null until answered
  final String note;

  bool get answered => result != null;

  /// A failed item must say what is wrong.
  bool get needsNote => result == ItemResult.fail && note.trim().isEmpty;

  ChecklistItem copyWith({ItemResult? result, String? note}) => ChecklistItem(
    id: id,
    question: question,
    result: result ?? this.result,
    note: note ?? this.note,
  );

  factory ChecklistItem.fromJson(Map<String, Object?> json) => ChecklistItem(
    id: json['id'] as String,
    question: json['question'] as String,
    result: switch (json['result']) {
      final String name => ItemResult.values.byName(name),
      _ => null,
    },
    note: json['note'] as String? ?? '',
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'question': question,
    if (result case final result?) 'result': result.name,
    if (note.isNotEmpty) 'note': note,
  };

  @override
  List<Object?> get props => [id, question, result, note];
}
// #enddocregion item

// #docregion inspection
/// Where an inspection is in its life. [waiting] means submitted on the
/// device but not yet received by the server.
enum InspectionStatus { assigned, inProgress, waiting, submitted }

/// A visit to one site, with its checklist.
final class Inspection extends Equatable {
  const Inspection({
    required this.id,
    required this.site,
    required this.address,
    required this.due,
    required this.items,
    this.status = InspectionStatus.assigned,
  });

  final String id;
  final String site;
  final String address;
  final DateTime due;
  final List<ChecklistItem> items;
  final InspectionStatus status;

  int get answeredCount => items.where((i) => i.answered).length;
  int get failedCount => items.where((i) => i.result == ItemResult.fail).length;

  /// Submitted inspections are read-only, on the device and the server.
  bool get editable =>
      status == InspectionStatus.assigned ||
      status == InspectionStatus.inProgress;

  /// Returns a copy with one item answered. The first answer moves an
  /// assigned inspection to in progress.
  Inspection answer(String itemId, {ItemResult? result, String? note}) =>
      copyWith(
        status: InspectionStatus.inProgress,
        items: [
          for (final item in items)
            item.id == itemId
                ? item.copyWith(result: result, note: note)
                : item,
        ],
      );

  /// Why this inspection cannot be submitted yet; empty when it can.
  List<SubmitProblem> problems() => [
    if (items.length - answeredCount case final n when n > 0) Unanswered(n),
    for (final item in items)
      if (item.needsNote) MissingNote(item),
  ];

  Inspection copyWith({List<ChecklistItem>? items, InspectionStatus? status}) =>
      Inspection(
        id: id,
        site: site,
        address: address,
        due: due,
        items: items ?? this.items,
        status: status ?? this.status,
      );
  // #enddocregion inspection

  factory Inspection.fromJson(Map<String, Object?> json) => Inspection(
    id: json['id'] as String,
    site: json['site'] as String,
    address: json['address'] as String,
    due: DateTime.parse(json['due'] as String),
    items: [
      for (final item in json['items'] as List<Object?>)
        ChecklistItem.fromJson(item as Map<String, Object?>),
    ],
    status: InspectionStatus.values.byName(
      json['status'] as String? ?? 'assigned',
    ),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'site': site,
    'address': address,
    'due': due.toIso8601String(),
    'items': [for (final item in items) item.toJson()],
    'status': status.name,
  };

  @override
  List<Object?> get props => [id, site, address, due, items, status];
  // #docregion inspection
}
// #enddocregion inspection

// #docregion problems
/// A reason why an inspection cannot be submitted. Sealed, so the screen
/// that explains problems must handle every kind.
sealed class SubmitProblem extends Equatable {
  const SubmitProblem();
}

final class Unanswered extends SubmitProblem {
  const Unanswered(this.count);
  final int count;

  @override
  List<Object?> get props => [count];
}

final class MissingNote extends SubmitProblem {
  const MissingNote(this.item);
  final ChecklistItem item;

  @override
  List<Object?> get props => [item];
}
// #enddocregion problems
