import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/gamification/xp.dart';
import '../../core/models/exam.dart';
import '../../core/models/subject.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/providers/streak_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/verify_pill.dart';
import '../main/widgets/app_nav_bar.dart';
import '../subjects/subject_sheet.dart';
import 'home_copy.dart';
import 'widgets/hero_card.dart';
import 'widgets/home_header.dart';
import 'widgets/start_exam_sheet.dart';
import 'widgets/stat_tiles.dart';
import 'widgets/subject_cards.dart';
import 'widgets/week_chart.dart';

/// Reads everything Home needs from the providers and hands it to [HomeView].
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    // In parallel, and neither throws: a failed refresh leaves the cached
    // content on screen rather than emptying the page.
    await Future.wait([
      ref.read(statsProvider.notifier).refresh(),
      ref.read(sessionsProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox.shrink();

    final sessions = ref.watch(sessionsProvider).valueOrNull?.value ?? const [];
    final stats = ref.watch(statsProvider).valueOrNull?.value;
    final subjects = ref.watch(subjectsProvider).valueOrNull?.value ?? const [];
    final open = ref.watch(openOfflineSessionProvider) ??
        sessions.where((s) => s.isInProgress).firstOrNull;

    return HomeView(
      firstName: user.firstName,
      avatarUrl: user.avatarUrl,
      emailConfirmed: user.isEmailVerified,
      streak: ref.watch(streakProvider),
      sessions: sessions,
      stats: stats,
      mySubjects: [
        for (final s in subjects)
          if (user.pinnedSubjects.contains(s.id)) s,
      ],
      inProgress: open,
      today: DateTime.now(),
      onRefresh: () => _refresh(ref),
      onContinue: (session) => context.push(AppRoutes.exam(session.id)),
      onStart: (subject) => showStartExamSheet(context, subject),
      onPickSubjects: () => showSubjectSheet(context),
      onStreak: () => context.push(AppRoutes.achievements),
      onHistory: () => context.go(AppRoutes.history),
      onSeeAll: () => context.push(AppRoutes.mySubjects),
      onVerify: () => context.push(AppRoutes.verifyEmail),
    );
  }
}

/// What Home looks like, from plain data. Holds no app state, so it can be
/// rendered on its own.
class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.firstName,
    this.avatarUrl,
    required this.emailConfirmed,
    required this.streak,
    required this.sessions,
    required this.stats,
    required this.mySubjects,
    required this.inProgress,
    required this.today,
    required this.onRefresh,
    required this.onContinue,
    required this.onStart,
    required this.onPickSubjects,
    required this.onStreak,
    required this.onHistory,
    required this.onSeeAll,
    required this.onVerify,
  });

  final String firstName;
  final String? avatarUrl;
  final bool emailConfirmed;
  final int streak;
  final List<SessionSummary> sessions;
  final StudentStats? stats;
  final List<Subject> mySubjects;
  final SessionSummary? inProgress;
  final DateTime today;
  final Future<void> Function() onRefresh;
  final ValueChanged<SessionSummary> onContinue;
  final ValueChanged<Subject> onStart;
  final VoidCallback onPickSubjects;
  final VoidCallback onStreak;
  final VoidCallback onHistory;
  final VoidCallback onSeeAll;
  final VoidCallback onVerify;

  /// Home shows a few subjects; the rest live behind "See all" (MOBILE-9).
  static const shownSubjects = 3;

  @override
  Widget build(BuildContext context) {
    final xp = Xp.forSessions(sessions);
    final open = inProgress;
    final first = mySubjects.firstOrNull;
    final bestScores = {
      for (final s in stats?.perSubject ?? const <SubjectStats>[])
        if (s.attempts > 0) s.subjectCode: s.bestScore,
    };

    final hero = open != null
        ? HeroCard(
            title: HomeCopy.continueTitle(open.subjectCode),
            line: HomeCopy.continueLine,
            button: HomeCopy.continueButton,
            onTap: () => onContinue(open),
          )
        : first != null
            ? HeroCard(
                title: HomeCopy.startTitle(first.code),
                line: HomeCopy.startLine,
                button: HomeCopy.startButton,
                onTap: () => onStart(first),
              )
            : HeroCard(
                title: HomeCopy.pickTitle,
                line: HomeCopy.pickLine,
                button: HomeCopy.pickButton,
                onTap: onPickSubjects,
              );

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
            onRefresh: onRefresh,
            color: AppColors.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                24 + AppNavBar.reservedFor(context),
              ),
              children: [
                HomeHeader(
                  firstName: firstName,
                  avatarUrl: avatarUrl,
                  level: Xp.levelFor(xp),
                  levelProgress: Xp.progressWithin(xp),
                  streak: streak,
                  onStreak: onStreak,
                ),
                const SizedBox(height: 24),
                Text(
                  HomeCopy.title,
                  style: AppTypography.brand(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    height: 1.05,
                    color: Pastels.ink,
                  ),
                ),
                const SizedBox(height: 18),
                if (!emailConfirmed) ...[
                  VerifyPill(onTap: onVerify),
                  const SizedBox(height: 14),
                ],
                hero,
                const SizedBox(height: 14),
                StatTiles(
                  examsTaken: stats?.totalExams ?? 0,
                  averageScore: stats?.averageScore ?? 0,
                  onOpen: onHistory,
                ),
                if (mySubjects.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _SectionHeading(
                    title: HomeCopy.yourSubjects,
                    action: mySubjects.length > shownSubjects
                        ? HomeCopy.seeAll
                        : null,
                    onAction: onSeeAll,
                  ),
                  const SizedBox(height: 12),
                  SubjectCards(
                    subjects: mySubjects.take(shownSubjects).toList(),
                    bestScores: bestScores,
                    onStart: onStart,
                  ),
                ],
                const SizedBox(height: 28),
                const _SectionHeading(title: HomeCopy.thisWeek),
                const SizedBox(height: 12),
                WeekChart(sessions: sessions, today: today),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OneLineText(
            title,
            style: AppTypography.brand(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Pastels.ink,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: AppColors.primary,
              textStyle: AppTypography.brand(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(action!),
          ),
      ],
    );
  }
}
