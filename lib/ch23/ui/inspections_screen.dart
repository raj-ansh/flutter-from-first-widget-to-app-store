import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ch16/api_exception.dart';
import '../data/auth_controller.dart';
import '../data/inspection_repository.dart';
import '../domain/inspection.dart';
import '../l10n/sitecheck_localizations.dart';
import 'inspections_view_model.dart';

// #docregion screen
/// The inspector's list. The view model lives as long as the screen.
class InspectionsScreen extends StatelessWidget {
  const InspectionsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => InspectionsViewModel(
      context.read<InspectionRepository>(),
      context.read<AuthController>(),
    )..load(),
    child: const _InspectionsView(),
  );
}

class _InspectionsView extends StatelessWidget {
  const _InspectionsView();

  @override
  Widget build(BuildContext context) {
    final t = SiteCheckLocalizations.of(context);
    final vm = context.watch<InspectionsViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(t.inspectionsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: t.signOut,
            onPressed: () => _signOut(context, vm.waiting),
          ),
        ],
      ),
      body: switch (vm) {
        InspectionsViewModel(:final error?, inspections: []) => _ErrorView(
          message: switch (error) {
            final ApiException e when isOffline(e) => t.offlineError,
            _ => t.loadFailed,
          },
          onRetry: vm.load,
        ),
        InspectionsViewModel(loading: true, inspections: []) => const Center(
          child: CircularProgressIndicator(),
        ),
        _ => RefreshIndicator(
          onRefresh: vm.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (vm.offline) _Banner(icon: Icons.cloud_off, text: t.offline),
              if (vm.waiting > 0)
                _Banner(
                  icon: Icons.outbox_outlined,
                  text: t.waiting(vm.waiting),
                  action: TextButton(
                    onPressed: vm.loading ? null : vm.load,
                    child: Text(t.sendNow),
                  ),
                ),
              for (final inspection in vm.inspections)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InspectionCard(
                    inspection: inspection,
                    onTap: () async {
                      await context.push('/inspections/${inspection.id}');
                      vm.showSaved(); // the checklist may have changed it
                    },
                  ),
                ),
            ],
          ),
        ),
      },
    );
  }
  // #enddocregion screen

  // #docregion sign-out
  /// Signing out deletes the device copy, so warn about unsent reports.
  Future<void> _signOut(BuildContext context, int waiting) async {
    final auth = context.read<AuthController>();
    if (waiting > 0) {
      final t = SiteCheckLocalizations.of(context);
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.signOutTitle),
          content: Text(t.signOutWarning(waiting)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.signOut),
            ),
          ],
        ),
      );
      if (sure != true) return;
    }
    await auth.signOut();
  }

  // #enddocregion sign-out
  // #docregion screen
}
// #enddocregion screen

// #docregion card
/// One inspection in the list: site, address, due date, progress and
/// status.
class InspectionCard extends StatelessWidget {
  const InspectionCard({
    super.key,
    required this.inspection,
    required this.onTap,
  });

  final Inspection inspection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = SiteCheckLocalizations.of(context);
    final theme = Theme.of(context);
    final i = inspection;
    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(i.site, style: theme.textTheme.titleMedium),
                  ),
                  _StatusChip(status: i.status),
                ],
              ),
              const SizedBox(height: 4),
              Text('${i.address} · ${t.due(i.due)}'),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: i.answeredCount / i.items.length,
                semanticsLabel: t.progress(i.answeredCount, i.items.length),
              ),
              const SizedBox(height: 4),
              Text(
                t.progress(i.answeredCount, i.items.length),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// #enddocregion card

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final InspectionStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (status) {
      InspectionStatus.assigned => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      InspectionStatus.inProgress => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      InspectionStatus.waiting => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      InspectionStatus.submitted => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          SiteCheckLocalizations.of(context).status(status.name),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          child: Row(
            children: [
              Icon(icon, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            child: Text(SiteCheckLocalizations.of(context).tryAgain),
          ),
        ],
      ),
    ),
  );
}
