import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/exam.dart';
import '../../core/models/subject.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/round_back_button.dart';
import '../../shared/widgets/verify_pill.dart';
import '../auth/widgets/auth_inputs.dart';
import '../home/widgets/start_exam_sheet.dart';
import '../home/widgets/subject_cards.dart';
import '../main/widgets/app_nav_bar.dart';
import '../subjects/subject_sheet.dart';
import 'practice_copy.dart';
import '../../shared/widgets/skeleton.dart';

/// The Practice tab: every subject the student picked, ready to start.
class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key, this.standalone = false});

  /// Opened from Home's "See all" as its own page, so it gets a back button.
  /// As the Practice tab it has none, like every tab.
  final bool standalone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox.shrink();
    final subjects = ref.watch(subjectsProvider);
    final stats = ref.watch(statsProvider).valueOrNull?.value;
    final all = subjects.valueOrNull?.value;

    return PracticeView(
      mySubjects: all == null
          ? null
          : [
              for (final s in all)
                if (user.pinnedSubjects.contains(s.id)) s,
            ],
      loadFailed: all == null && subjects.hasError,
      perSubject: stats?.perSubject ?? const [],
      emailConfirmed: user.isEmailVerified,
      onRefresh: () => ref.read(subjectsProvider.notifier).refresh(),
      onStart: (s) => showStartExamSheet(context, s),
      onBrowse: () => context.push(AppRoutes.allSubjects),
      onPickSubjects: () => showSubjectSheet(context),
      onVerify: () => context.push(AppRoutes.verifyEmail),
      onBack: standalone ? () => Navigator.of(context).maybePop() : null,
    );
  }
}

/// What Practice looks like, from plain data, so it can be rendered alone.
class PracticeView extends StatefulWidget {
  const PracticeView({
    super.key,
    required this.mySubjects,
    required this.loadFailed,
    required this.perSubject,
    required this.emailConfirmed,
    required this.onRefresh,
    required this.onStart,
    required this.onBrowse,
    required this.onPickSubjects,
    required this.onVerify,
    this.onBack,
  });

  /// Null while the subject list is still loading.
  final List<Subject>? mySubjects;
  final bool loadFailed;
  final List<SubjectStats> perSubject;
  final bool emailConfirmed;
  final Future<void> Function() onRefresh;
  final ValueChanged<Subject> onStart;
  final VoidCallback onBrowse;
  final VoidCallback onPickSubjects;
  final VoidCallback onVerify;
  final VoidCallback? onBack;

  @override
  State<PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<PracticeView> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Subject> _matching(List<Subject> subjects) {
    final needle = _query.trim().toLowerCase();
    if (needle.isEmpty) return subjects;
    return subjects
        .where(
          (s) =>
              s.code.toLowerCase().contains(needle) ||
              s.title.toLowerCase().contains(needle),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final mine = widget.mySubjects;
    final bestScores = {
      for (final s in widget.perSubject)
        if (s.attempts > 0) s.subjectCode: s.bestScore,
    };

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
            onRefresh: widget.onRefresh,
            color: AppColors.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                24 + AppNavBar.reservedFor(context),
              ),
              children: [
                if (widget.onBack != null) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: RoundBackButton(onTap: widget.onBack!),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  PracticeCopy.title,
                  style: AppTypography.brand(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    color: Pastels.ink,
                  ),
                ),
                const SizedBox(height: 16),
                PillField(
                  controller: _search,
                  hint: PracticeCopy.search,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 10),
                _BrowseButton(onTap: widget.onBrowse),
                const SizedBox(height: 16),
                if (!widget.emailConfirmed) ...[
                  VerifyPill(onTap: widget.onVerify),
                  const SizedBox(height: 16),
                ],
                if (mine == null && widget.loadFailed)
                  _Message(
                    text: PracticeCopy.loadFailed,
                    button: PracticeCopy.retry,
                    onTap: widget.onRefresh,
                  )
                else if (mine == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: SkeletonCards(count: 3, height: 168, radius: 28),
                  )
                else if (mine.isEmpty)
                  _Message(
                    text: PracticeCopy.noneYet,
                    button: PracticeCopy.pickSubjects,
                    onTap: widget.onPickSubjects,
                  )
                else if (_matching(mine).isEmpty)
                  const _Message(text: PracticeCopy.noMatch)
                else
                  SubjectCards(
                    subjects: _matching(mine),
                    bestScores: bestScores,
                    onStart: widget.onStart,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrowseButton extends StatelessWidget {
  const _BrowseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(side: BorderSide(color: Color(0xFFDCE3EE))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const AppIcon(
                  HugeIcons.strokeRoundedBook02,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OneLineText(
                    PracticeCopy.browseAll,
                    style: AppTypography.brand(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Pastels.ink,
                    ),
                  ),
                ),
                const AppIcon(
                  HugeIcons.strokeRoundedArrowRight01,
                  size: 18,
                  color: Pastels.ink,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An empty or error state: one line, and a button when there's an action.
class _Message extends StatelessWidget {
  const _Message({required this.text, this.button, this.onTap});

  final String text;
  final String? button;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OneLineText(
            text,
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Pastels.muted,
            ),
          ),
          if (button != null) ...[
            const SizedBox(height: 16),
            SubmitPill(label: button!, onPressed: onTap),
          ],
        ],
      ),
    );
  }
}
