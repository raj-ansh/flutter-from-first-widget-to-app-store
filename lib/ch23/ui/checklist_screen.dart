import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/inspection_repository.dart';
import '../domain/inspection.dart';
import '../l10n/sitecheck_localizations.dart';
import 'checklist_view_model.dart';
import 'theme.dart';

/// One inspection's checklist.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        ChecklistViewModel(context.read<InspectionRepository>(), id),
    child: const _ChecklistView(),
  );
}

class _ChecklistView extends StatelessWidget {
  const _ChecklistView();

  @override
  Widget build(BuildContext context) {
    final t = SiteCheckLocalizations.of(context);
    final vm = context.watch<ChecklistViewModel>();
    final inspection = vm.inspection;
    if (inspection == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(t.notFound)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(inspection.site),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: inspection.answeredCount / inspection.items.length,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${inspection.address} · ${t.due(inspection.due)}\n'
            '${t.progress(inspection.answeredCount, inspection.items.length)}',
          ),
          if (vm.saveFailed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                t.saveFailed,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          for (final item in inspection.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ChecklistItemCard(
                key: ValueKey(item.id),
                item: item,
                enabled: inspection.editable,
                showProblems: vm.showProblems,
                onResult: (result) => vm.answer(item.id, result),
                onNote: (note) => vm.note(item.id, note),
              ),
            ),
        ],
      ),
      bottomNavigationBar: inspection.editable
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: vm.submitting ? null : () => _submit(context, vm),
                  icon: const Icon(Icons.send),
                  label: Text(t.submit),
                ),
              ),
            )
          : null,
    );
  }

  // #docregion submit
  Future<void> _submit(BuildContext context, ChecklistViewModel vm) async {
    final t = SiteCheckLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context); // the app's, not ours
    final navigator = Navigator.of(context);
    final outcome = await vm.submit();
    final message = switch (outcome) {
      Incomplete(:final problems) =>
        problems.map((problem) => describeProblem(problem, t)).join('\n'),
      Sent() => t.sent,
      Queued() => t.queued,
    };
    if (outcome is! Incomplete) navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
  // #enddocregion submit
}

// #docregion describe
/// A sentence for the inspector. The switch must handle every kind of
/// [SubmitProblem], because the class is sealed.
String describeProblem(SubmitProblem problem, SiteCheckLocalizations t) =>
    switch (problem) {
      Unanswered(:final count) => t.unanswered(count),
      MissingNote(:final item) => t.missingNote(item.question),
    };
// #enddocregion describe

// #docregion item-card
/// One question: Pass, Fail or N/A, and a note when it fails.
class ChecklistItemCard extends StatefulWidget {
  const ChecklistItemCard({
    super.key,
    required this.item,
    required this.enabled,
    required this.showProblems,
    required this.onResult,
    required this.onNote,
  });

  final ChecklistItem item;
  final bool enabled;
  final bool showProblems;
  final ValueChanged<ItemResult> onResult;
  final ValueChanged<String> onNote;

  @override
  State<ChecklistItemCard> createState() => _ChecklistItemCardState();
}

class _ChecklistItemCardState extends State<ChecklistItemCard> {
  // Created once with the saved note; afterwards the field owns the text.
  late final _note = TextEditingController(text: widget.item.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = SiteCheckLocalizations.of(context);
    final theme = Theme.of(context);
    final item = widget.item;
    final colors = switch (item.result) {
      final result? => ResultColors.of(context).forResult(result),
      null => null,
    };
    final problem = widget.showProblems && (!item.answered || item.needsNote);
    return Card.outlined(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: problem
            ? BorderSide(color: theme.colorScheme.error, width: 2)
            : BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.question, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            // #docregion segments
            SegmentedButton<ItemResult>(
              segments: [
                ButtonSegment(
                  value: ItemResult.pass,
                  icon: const Icon(Icons.check),
                  label: Text(t.pass),
                ),
                ButtonSegment(
                  value: ItemResult.fail,
                  icon: const Icon(Icons.close),
                  label: Text(t.fail),
                ),
                ButtonSegment(
                  value: ItemResult.notApplicable,
                  icon: const Icon(Icons.remove),
                  label: Text(t.notApplicable),
                ),
              ],
              selected: {?item.result},
              emptySelectionAllowed: true, // nothing chosen yet
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: colors?.background,
                selectedForegroundColor: colors?.foreground,
              ),
              onSelectionChanged: widget.enabled
                  ? (selection) {
                      // Tapping the chosen answer again would clear it.
                      if (selection.isNotEmpty) {
                        widget.onResult(selection.single);
                      }
                    }
                  : null,
            ),
            if (item.result == ItemResult.fail) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                enabled: widget.enabled,
                decoration: InputDecoration(
                  labelText: t.note,
                  errorText: widget.showProblems && item.needsNote
                      ? t.noteRequired
                      : null,
                ),
                textCapitalization: TextCapitalization.sentences,
                maxLines: null,
                onChanged: widget.onNote,
              ),
            ],
            // #enddocregion segments
          ],
        ),
      ),
    );
  }
}
// #enddocregion item-card
