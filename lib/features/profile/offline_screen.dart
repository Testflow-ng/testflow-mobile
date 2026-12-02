import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/subject.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/offline/offline_sync.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/cloud_sheet.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/pill_button.dart';
import '../../shared/widgets/round_back_button.dart';
import '../../shared/widgets/skeleton.dart';
import '../history/widgets/history_parts.dart';
import 'profile_sheets.dart' show showProfileSheet;
import 'widgets/profile_list.dart';

/// Every word on Downloads, run through the humanizer (RULE.md TEXT-1).
class DownloadsCopy {
  DownloadsCopy._();

  static const title = 'Downloads';
  static const lead =
      'Download a subject and sit it with no connection. Scores upload when you’re back online.';
  static const mySubjects = 'My subjects';
  static const noneMine = 'No subjects picked yet';
  static const noneMineLine = 'Pick your subjects first';
  static const alsoDownloaded = 'Also downloaded';
  static const everySubject = 'Every subject';
  static const showAll = 'Show every subject';
  static const hide = 'Hide';
  static String questions(int n) => '$n questions';
  static String downloadedLine(int n, String size) => '$n questions, $size';
  static const download = 'Download';
  static const remove = 'Remove download';

  static const storage = 'On this phone';
  static String storageLine(int n, String size) =>
      '${n == 1 ? '1 subject' : '$n subjects'}, $size';
  static const checkNew = 'Check for new questions';
  static const checkNewLine = 'Only downloads what changed';
  static const removeAll = 'Remove all downloads';

  static const uploading = 'Uploading your exams';
  static String waiting(int n) =>
      n == 1 ? '1 exam waiting to upload' : '$n exams waiting to upload';
  static const safe = "They're saved on this phone. Nothing is lost.";
  static const retry = 'Retry';

  static const noCatalogue = "Subjects haven't loaded.";
  static const noCatalogueLine = 'Connect once, then come back to download.';

  static String removeTitle(String code) => 'Remove $code?';
  static const removeLead = 'The questions leave this phone. Your scores stay.';
  static const removeAllTitle = 'Remove all downloads?';
  static const removeAllLead =
      "You can't sit these offline until you download them again.";
  static const removeButton = 'Remove';
  static const keep = 'Keep them';
}

/// Pick subjects, keep them on the phone, sit them anywhere. The student's
/// own subjects come first; the rest sit behind a toggle so nobody downloads
/// hundreds of megabytes by accident.
class OfflineScreen extends ConsumerStatefulWidget {
  const OfflineScreen({super.key});

  @override
  ConsumerState<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends ConsumerState<OfflineScreen> {
  bool _showAll = false;

  Future<bool> _confirm(String title, String lead) async {
    final yes = await showProfileSheet<bool>(
      context,
      _ConfirmSheet(title: title, lead: lead),
    );
    return yes == true;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final subjects = ref.watch(subjectsProvider);
    final library = ref.watch(banksProvider);
    final sync = ref.watch(offlineSyncProvider);
    final banks = ref.read(banksProvider.notifier);

    final catalogue = subjects.valueOrNull?.value;
    final pinned = user?.pinnedSubjects ?? const <String>[];
    final mine = [...?catalogue?.where((s) => pinned.contains(s.id))];
    final others = [...?catalogue?.where((s) => !pinned.contains(s.id))];
    // Dropped from the combination but still on the phone: it has to stay
    // reachable, or it can never be removed.
    final stray = others.where((s) => library.isDownloaded(s.id)).toList();

    Widget row(Subject s) => _DownloadRow(
          subject: s,
          library: library,
          onDownload: () => banks.download(s.id),
          onRemove: () async {
            if (await _confirm(
              DownloadsCopy.removeTitle(s.code),
              DownloadsCopy.removeLead,
            )) {
              await banks.remove(s.id);
            }
          },
        );

    final children = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: RoundBackButton(onTap: () => context.pop()),
      ),
      const SizedBox(height: 18),
      Text(
        DownloadsCopy.title,
        style: AppTypography.brand(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
          color: Pastels.ink,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        DownloadsCopy.lead,
        style: AppTypography.brand(
          fontSize: 15,
          height: 1.4,
          color: Pastels.muted,
        ),
      ),
      const SizedBox(height: 20),
      if (sync.hasPending || sync.isSyncing) ...[
        _SyncCard(
          state: sync,
          onRetry: () => ref.read(offlineSyncProvider.notifier).sync(),
        ),
        const SizedBox(height: 16),
      ],
    ];

    if (catalogue == null && subjects.isLoading) {
      children.add(const SkeletonCards(count: 4, height: 68));
    } else if (catalogue == null || catalogue.isEmpty) {
      children.add(
        const HistoryMessage(
          pose: CloudPose.sad,
          text: DownloadsCopy.noCatalogue,
          line: DownloadsCopy.noCatalogueLine,
        ),
      );
    } else {
      children.addAll([
        const HistorySection(DownloadsCopy.mySubjects),
        const SizedBox(height: 12),
        ProfileList(
          rows: mine.isEmpty
              ? [
                  const ProfileRow(
                    icon: HugeIcons.strokeRoundedBook02,
                    pastel: Pastels.lavender,
                    label: DownloadsCopy.noneMine,
                    line: DownloadsCopy.noneMineLine,
                  ),
                ]
              : [for (final s in mine) row(s)],
        ),
        if (stray.isNotEmpty) ...[
          const SizedBox(height: 24),
          const HistorySection(DownloadsCopy.alsoDownloaded),
          const SizedBox(height: 12),
          ProfileList(rows: [for (final s in stray) row(s)]),
        ],
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _showAll = !_showAll),
            style: TextButton.styleFrom(shape: const StadiumBorder()),
            child: Text(
              _showAll ? DownloadsCopy.hide : DownloadsCopy.showAll,
              style: AppTypography.brand(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        if (_showAll) ...[
          const SizedBox(height: 8),
          const HistorySection(DownloadsCopy.everySubject),
          const SizedBox(height: 12),
          ProfileList(
            rows: [
              for (final s in others)
                if (!library.isDownloaded(s.id)) row(s),
            ],
          ),
        ],
      ]);
    }

    if (library.banks.isNotEmpty) {
      children.addAll([
        const SizedBox(height: 24),
        ProfileList(
          rows: [
            ProfileRow(
              icon: HugeIcons.strokeRoundedSmartPhone01,
              pastel: Pastels.sky,
              label: DownloadsCopy.storage,
              line: DownloadsCopy.storageLine(
                library.banks.length,
                library.totalSizeLabel,
              ),
            ),
            ProfileRow(
              icon: HugeIcons.strokeRoundedRefresh,
              pastel: Pastels.mint,
              label: DownloadsCopy.checkNew,
              line: DownloadsCopy.checkNewLine,
              onTap: banks.refreshAll,
            ),
            ProfileRow(
              icon: HugeIcons.strokeRoundedDelete02,
              pastel: const Pastel(Color(0xFFFFE4DE), Color(0xFFC4320A)),
              label: DownloadsCopy.removeAll,
              onTap: () async {
                if (await _confirm(
                  DownloadsCopy.removeAllTitle,
                  DownloadsCopy.removeAllLead,
                )) {
                  await banks.removeAll();
                }
              },
            ),
          ],
        ),
      ]);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Pastels.page,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              await ref.read(subjectsProvider.notifier).refresh();
              await banks.refreshAll();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                28 + MediaQuery.paddingOf(context).bottom,
              ),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// One subject: download it, or remove it once it's on the phone.
class _DownloadRow extends StatelessWidget {
  const _DownloadRow({
    required this.subject,
    required this.library,
    required this.onDownload,
    required this.onRemove,
  });

  final Subject subject;
  final BankLibrary library;
  final VoidCallback onDownload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final meta = library.metaFor(subject.id);
    final busy = library.isBusy(subject.id);
    final error = library.errors[subject.id];
    final done = meta != null;
    final p = done ? Pastels.mint : Pastels.sky;

    return InkWell(
      onTap: busy ? null : (done ? onRemove : onDownload),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration:
                    BoxDecoration(color: p.fill, shape: BoxShape.circle),
                child: Center(
                  child: AppIcon(
                    done
                        ? HugeIcons.strokeRoundedCheckmarkCircle02
                        : HugeIcons.strokeRoundedDownload04,
                    size: 20,
                    color: p.deep,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OneLineText(
                      subject.code,
                      style: AppTypography.brand(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Pastels.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    OneLineText(
                      error ??
                          (done
                              ? DownloadsCopy.downloadedLine(
                                  meta.questionCount,
                                  meta.sizeLabel,
                                )
                              : subject.displayTitle ??
                                  DownloadsCopy.questions(
                                    subject.questionCount,
                                  )),
                      style: AppTypography.brand(
                        fontSize: 13,
                        color: error != null
                            ? const Color(0xFFC4320A)
                            : Pastels.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (busy)
                const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.primary,
                  ),
                )
              else
                IconButton(
                  tooltip: done ? DownloadsCopy.remove : DownloadsCopy.download,
                  onPressed: done ? onRemove : onDownload,
                  icon: AppIcon(
                    done
                        ? HugeIcons.strokeRoundedDelete02
                        : HugeIcons.strokeRoundedDownload04,
                    size: 20,
                    color: done ? Pastels.muted : AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Exams waiting to upload, said plainly, with a retry.
class _SyncCard extends StatelessWidget {
  const _SyncCard({required this.state, required this.onRetry});

  final SyncState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failed = state.lastError != null && !state.isSyncing;
    final p = failed ? Pastels.butter : Pastels.sky;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          if (state.isSyncing)
            const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.primary,
              ),
            )
          else
            AppIcon(
              HugeIcons.strokeRoundedCloudUpload,
              size: 22,
              color: p.deep,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OneLineText(
                  state.isSyncing
                      ? DownloadsCopy.uploading
                      : DownloadsCopy.waiting(state.pending),
                  style: AppTypography.brand(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Pastels.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.lastError ?? DownloadsCopy.safe,
                  style: AppTypography.brand(fontSize: 13, color: p.deep),
                ),
              ],
            ),
          ),
          if (!state.isSyncing)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(shape: const StadiumBorder()),
              child: Text(
                DownloadsCopy.retry,
                style: AppTypography.brand(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.title, required this.lead});

  final String title;
  final String lead;

  @override
  Widget build(BuildContext context) {
    return CloudSheet(
      title: title,
      lead: lead,
      pose: CloudPose.think,
      handle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillButton(
            label: DownloadsCopy.removeButton,
            expand: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(shape: const StadiumBorder()),
              child: Text(
                DownloadsCopy.keep,
                style: AppTypography.brand(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Pastels.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
