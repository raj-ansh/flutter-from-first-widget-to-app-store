import '../domain/inspection.dart';

/// The fire-safety checklist every sample inspection uses.
const _checklist = [
  ChecklistItem(id: 'exits', question: 'Fire exits are clear and signed'),
  ChecklistItem(
    id: 'extinguishers',
    question: 'Extinguishers are charged and tagged',
  ),
  ChecklistItem(id: 'alarm', question: 'The alarm panel shows no faults'),
  ChecklistItem(id: 'lighting', question: 'Emergency lighting works'),
  ChecklistItem(id: 'first-aid', question: 'The first aid kit is complete'),
  ChecklistItem(id: 'wiring', question: 'No exposed or damaged wiring'),
];

/// Inspections for the fake API, the test server and the tests. Fixed
/// dates keep screenshots and tests the same on every run.
List<Inspection> sampleInspections() => [
  Inspection(
    id: 'INS-1042',
    site: 'Riverside Warehouse',
    address: '14 Dock Road',
    due: DateTime(2027, 1, 11),
    items: _checklist,
  ),
  Inspection(
    id: 'INS-1043',
    site: 'Northgate Primary School',
    address: '2 College Lane',
    due: DateTime(2027, 1, 12),
    items: _checklist,
  ),
  Inspection(
    id: 'INS-1044',
    site: 'Harbor View Offices',
    address: '88 Quay Street',
    due: DateTime(2027, 1, 14),
    items: _checklist,
  ),
];
