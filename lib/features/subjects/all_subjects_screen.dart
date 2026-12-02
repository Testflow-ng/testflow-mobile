import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/subject.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/dropdown_pill.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/round_back_button.dart';
import '../auth/widgets/auth_inputs.dart';
import '../home/widgets/start_exam_sheet.dart';
import '../practice/practice_copy.dart';
import '../../shared/widgets/skeleton.dart';

/// Every subject in the database, with search, level filters and a pin on
/// each row. Built for hundreds of rows (RULE.md MOBILE-9).
class AllSubjectsScreen extends ConsumerWidget {
  const AllSubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectsProvider);
    final pinned = ref.watch(
      authProvider.select((s) => s.user?.pinnedSubjects ?? const <String>[]),
    );

    Future<void> togglePin(Subject subject) async {
      try {
        await ref.read(authProvider.notifier).togglePinnedSubject(subject.id);
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text(PracticeCopy.pinFailed),
            ),
          );
      }
    }

    return AllSubjectsView(
      subjects: subjects.valueOrNull?.value,
      loadFailed: subjects.valueOrNull == null && subjects.hasError,
      pinned: pinned.toSet(),
      onRetry: () => ref.read(subjectsProvider.notifier).refresh(),
      onTogglePin: togglePin,
      onStart: (s) => showStartExamSheet(context, s),
      onBack: () => Navigator.of(context).maybePop(),
    );
  }
}

/// The levels in the data, in order, so the chips follow the database
/// (RULE.md ARCH-5): post-UTME first, then 100, 200...
List<String> subjectLevels(List<Subject> subjects) {
  final levels = {
    for (final s in subjects)
      if (s.level != null && s.level!.isNotEmpty) s.level!,
  }.toList()
    ..sort((a, b) {
      final na = int.tryParse(a) ?? -1;
      final nb = int.tryParse(b) ?? -1;
      return na != nb ? na.compareTo(nb) : a.compareTo(b);
    });
  return levels;
}

class AllSubjectsView extends StatefulWidget {
  const AllSubjectsView({
    super.key,
    required this.subjects,
    required this.loadFailed,
    required this.pinned,
    required this.onRetry,
    required this.onTogglePin,
    required this.onStart,
    required this.onBack,
  });

  /// Null while loading.
  final List<Subject>? subjects;
  final bool loadFailed;
  final Set<String> pinned;
  final VoidCallback onRetry;
  final ValueChanged<Subject> onTogglePin;
  final ValueChanged<Subject> onStart;
  final VoidCallback onBack;

  @override
  State<AllSubjectsView> createState() => _AllSubjectsViewState();
}

class _AllSubjectsViewState extends State<AllSubjectsView> {
  final _search = TextEditingController();
  String _query = '';
  String? _level;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Subject> _filtered(List<Subject> all) {
    final needle = _query.trim().toLowerCase();
    return [
      for (final s in all)
        if ((_level == null || s.level == _level) &&
            (needle.isEmpty ||
                s.code.toLowerCase().contains(needle) ||
                s.title.toLowerCase().contains(needle)))
          s,
    ]..sort((a, b) => a.code.compareTo(b.code));
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.subjects;
    final levels = all == null ? const <String>[] : subjectLevels(all);
    final shown = all == null ? const <Subject>[] : _filtered(all);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Pastels.page,
        body: SafeArea(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverList.list(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: RoundBackButton(onTap: widget.onBack),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      PracticeCopy.allTitle,
                      style: AppTypography.brand(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        color: Pastels.ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: PillField(
                            controller: _search,
                            hint: PracticeCopy.allSearch,
                            textInputAction: TextInputAction.search,
                            onChanged: (v) => setState(() => _query = v),
                          ),
                        ),
                        if (levels.length > 1) ...[
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 140),
                            child: DropdownPill(
                              semanticLabel: PracticeCopy.chooseLevel,
                              selected: _level ?? '',
                              onSelected: (v) =>
                                  setState(() => _level = v.isEmpty ? null : v),
                              options: [
                                const DropdownOption(
                                    '', PracticeCopy.allLevels),
                                for (final l in levels)
                                  DropdownOption(l, PracticeCopy.level(l)),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              if (all == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: widget.loadFailed
                      ? _Retry(onTap: widget.onRetry)
                      : const Padding(
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: SkeletonCards(count: 6, height: 72),
                          ),
                        ),
                )
              else if (shown.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: OneLineText(
                      PracticeCopy.noMatch,
                      alignment: Alignment.center,
                      style: AppTypography.brand(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Pastels.muted,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverList.separated(
                    itemCount: shown.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _SubjectRow(
                      subject: shown[i],
                      pinned: widget.pinned.contains(shown[i].id),
                      onTap: () => widget.onStart(shown[i]),
                      onPin: () => widget.onTogglePin(shown[i]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.subject,
    required this.pinned,
    required this.onTap,
    required this.onPin,
  });

  final Subject subject;
  final bool pinned;
  final VoidCallback onTap;
  final VoidCallback onPin;

  @override
  Widget build(BuildContext context) {
    final title = subject.displayTitle;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE6E9F0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OneLineText(
                      subject.code,
                      style: AppTypography.brand(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Pastels.ink,
                      ),
                    ),
                    if (title != null) ...[
                      const SizedBox(height: 2),
                      OneLineText(
                        title,
                        style: AppTypography.brand(
                          fontSize: 13,
                          color: Pastels.muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    OneLineText(
                      '${subject.questionCount} questions',
                      style: AppTypography.brand(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                selected: pinned,
                child: IconButton(
                  tooltip: pinned ? PracticeCopy.unpin : PracticeCopy.pin,
                  onPressed: onPin,
                  iconSize: 24,
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  icon: AppIcon(
                    HugeIcons.strokeRoundedStar,
                    size: 24,
                    strokeWidth: pinned ? 2.4 : 1.8,
                    color: pinned ? const Color(0xFFF5B929) : Pastels.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OneLineText(
            PracticeCopy.loadFailed,
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Pastels.muted,
            ),
          ),
          const SizedBox(height: 16),
          SubmitPill(label: PracticeCopy.retry, onPressed: onTap),
        ],
      ),
    );
  }
}
