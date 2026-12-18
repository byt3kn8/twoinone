import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'theme.dart';

/// Worker Home. For now: greeting and the database status card from
/// Sprint 1. The batch card and round buttons come in #18.
class WorkerHome extends ConsumerWidget {
  const WorkerHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(dbStatusProvider);
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l.homeGreeting, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
        const SizedBox(height: 4),
        Text(l.homeTagline, style: text.bodyLarge),
        const SizedBox(height: 24),
        switch (status) {
          AsyncData(:final value) => Card(
            child: ListTile(
              leading: Icon(value.cipher != null ? Icons.lock : Icons.lock_open),
              title: Text(value.cipher != null ? l.dbEncrypted : l.dbNotEncrypted),
              subtitle: Text(l.batchesSaved(value.batches)),
            ),
          ),
          AsyncError() => Card(
            child: ListTile(leading: const Icon(Icons.error_outline), title: Text(l.dbOpenError)),
          ),
          _ => const LinearProgressIndicator(),
        },
      ],
    );
  }
}
