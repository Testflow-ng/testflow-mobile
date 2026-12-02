import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/subject.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/offline/offline_sync.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/widgets.dart';
import 'widgets/settings_group.dart';

/// Pick subjects, keep them on the phone, sit them anywhere.
///
/// ## Why this screen exists at all
///
/// The app was built for students whose connection is a variable, not a
/// constant - the whole response cache is an admission of that. But caching
/// makes *reading* work offline, and an exam is not reading. Without a bank on
/// the phone, a student on a bus or in a lecture hall with no signal cannot
/// practise, which is exactly when they have twenty spare minutes.
///
/// ## Why the student's own subjects come first
///
/// A bank is measured in megabytes and the catalogue runs to twenty
/// departments. Offering the whole list first would invite someone to download
/// four hundred megabytes of subjects they are not sitting. Their combination is
/// at the top and everything else is behind a toggle - the same shape as the
/// Practice tab, for the same reason.
class OfflineScreen extends ConsumerStatefulWidget {
  const OfflineScreen({super.key});

  @override
  ConsumerState<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends ConsumerState<OfflineScreen> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(authProvider).user;
    final subjects = ref.watch(subjectsProvider);
    final library = ref.watch(banksProvider);
    final sync = ref.watch(offlineSyncProvider);

    final catalogue = subjects.valueOrNull?.value ?? const <Subject>[];
    final pinned = user?.pinnedSubjects ?? const <String>[];
    final mine = catalogue.where((s) => pinned.contains(s.id)).toList();
    final others = catalogue.where((s) => !pinned.contains(s.id)).toList();

    // A bank that was downloaded and then dropped from the combination still
    // has to be reachable, or the student cannot delete it.
    final downloadedButNotMine =
        others.where((s) => library.isDownloaded(s.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Offline')),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(subjectsProvider.notifier).refresh();
          await ref.read(banksProvider.notifier).refreshAll();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppDimens.screenPadding),
          children: [
            Text(
              'Download a subject and you can sit it with no connection. '
              'Your answers and scores upload themselves the moment you are '
              'back online.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppDimens.space5),
            if (sync.hasPending || sync.isSyncing) ...[
              _SyncBanner(state: sync),
              const SizedBox(height: AppDimens.space5),
            ],
            if (catalogue.isEmpty)
              const _NoCatalogue()
            else ...[
              SettingsGroup(
                title: 'My subjects',
                children: [
                  if (mine.isEmpty)
                    const SettingsRow(
                      icon: AppIcons.subjects,
                      label: 'No subjects picked yet',
                      value: 'Choose your combination first',
                    )
                  else
                    for (final subject in mine)
                      _SubjectRow(subject: subject, library: library),
                ],
              ),
              if (downloadedButNotMine.isNotEmpty) ...[
                const SizedBox(height: AppDimens.space6),
                SettingsGroup(
                  title: 'Also downloaded',
                  children: [
                    for (final subject in downloadedButNotMine)
                      _SubjectRow(subject: subject, library: library),
                  ],
                ),
              ],
              const SizedBox(height: AppDimens.space6),
              if (!_showAll)
                TextButton(
                  onPressed: () => setState(() => _showAll = true),
                  child: const Text('Show every subject'),
                )
              else ...[
                SettingsGroup(
                  title: 'Every subject',
                  children: [
                    for (final subject in others)
                      if (!library.isDownloaded(subject.id))
                        _SubjectRow(subject: subject, library: library),
                  ],
                ),
                const SizedBox(height: AppDimens.space3),
                TextButton(
                  onPressed: () => setState(() => _showAll = false),
                  child: const Text('Hide'),
                ),
              ],
            ],
            if (library.banks.isNotEmpty) ...[
              const SizedBox(height: AppDimens.space6),
              SettingsGroup(
                title: 'Storage',
                children: [
                  SettingsRow(
                    icon: AppIcons.storage,
                    label: 'On this phone',
                    value:
                        '${library.banks.length} subject${library.banks.length == 1 ? '' : 's'}  •  ${library.totalSizeLabel}',
                  ),
                  SettingsRow(
                    icon: AppIcons.refresh,
                    label: 'Check for new questions',
                    value: 'Only downloads what has changed',
                    onTap: () => ref.read(banksProvider.notifier).refreshAll(),
                  ),
                  SettingsRow(
                    icon: AppIcons.deleteAccount,
                    label: 'Remove all downloads',
                    tint: AppColors.danger,
                    onTap: _confirmRemoveAll,
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppDimens.space7),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRemoveAll() async {
    final sync = ref.read(offlineSyncProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove all downloads?'),
        content: Text(
          sync.hasPending
              // Worth being explicit: the two things live in different places
              // and a student about to free up space should not have to wonder
              // whether they are about to bin their own work.
              ? 'Your downloaded questions go, and you will not be able to sit '
                  'these subjects offline until you download them again. The '
                  '${sync.pending} paper${sync.pending == 1 ? '' : 's'} waiting '
                  'to upload are not affected.'
              : 'You will not be able to sit these subjects offline until you '
                  'download them again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(banksProvider.notifier).removeAll();
    }
  }
}

/// One subject, with the download as the trailing control.
class _SubjectRow extends ConsumerWidget {
  final Subject subject;
  final BankLibrary library;

  const _SubjectRow({required this.subject, required this.library});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final meta = library.metaFor(subject.id);
    final busy = library.isBusy(subject.id);
    final error = library.errors[subject.id];
    final downloaded = meta != null;

    final title = subject.displayTitle;

    return SettingsRow(
      icon: downloaded ? AppIcons.downloaded : AppIcons.download,
      tint: downloaded ? AppColors.success : null,
      label: subject.code,
      value: error ??
          (downloaded
              ? '${meta.questionCount} questions  •  ${meta.sizeLabel}'
              : title ?? '${subject.questionCount} questions'),
      onTap: busy
          ? null
          : () => downloaded
              ? _confirmRemove(context, ref)
              : ref.read(banksProvider.notifier).download(subject.id),
      trailing: busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : downloaded
              ? IconButton(
                  tooltip: 'Remove download',
                  icon: Icon(
                    AppIcons.deleteAccount,
                    size: 20,
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                  onPressed: () => _confirmRemove(context, ref),
                )
              : Icon(
                  AppIcons.download,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${subject.code}?'),
        content: const Text(
          'The questions come off this phone. Nothing you have already done is '
          'affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(banksProvider.notifier).remove(subject.id);
    }
  }
}

/// The state of the outbox, said out loud.
///
/// Students do not think in outboxes; they think "did my exam count?". This
/// answers that question in one line and gives them a retry, so the answer is
/// never "wait and hope".
class _SyncBanner extends ConsumerWidget {
  final SyncState state;

  const _SyncBanner({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final failed = state.lastError != null && !state.isSyncing;

    return Container(
      padding: const EdgeInsets.all(AppDimens.space4),
      decoration: BoxDecoration(
        color: (failed ? AppColors.warning : theme.colorScheme.primary)
            .withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.isSyncing)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              failed ? AppIcons.offline : AppIcons.syncing,
              size: 20,
              color: failed ? AppColors.warning : theme.colorScheme.primary,
            ),
          const SizedBox(width: AppDimens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.isSyncing
                      ? 'Uploading your papers'
                      : '${state.pending} paper${state.pending == 1 ? '' : 's'} waiting to upload',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  state.lastError ??
                      'They are saved on this phone. Nothing is lost.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (!state.isSyncing)
            TextButton(
              onPressed: () => ref.read(offlineSyncProvider.notifier).flush(),
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}

class _NoCatalogue extends StatelessWidget {
  const _NoCatalogue();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppDimens.space7),
      child: FloMessage(
        state: FloState.sleeping,
        title: 'Subjects have not loaded',
        body:
            'Connect once so TestFlow knows what is available, then come back '
            'here to download.',
      ),
    );
  }
}
