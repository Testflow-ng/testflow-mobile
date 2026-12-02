import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/subject.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/one_line_text.dart';
import '../../shared/widgets/round_back_button.dart';
import '../../shared/widgets/skeleton.dart';
import '../history/widgets/history_parts.dart';

/// Every word on the leaderboard, run through the humanizer (RULE.md TEXT-1).
class LeaderboardCopy {
  LeaderboardCopy._();

  static const title = 'Leaderboard';
  static String detail(int questions, int minutes) =>
      '$questions questions, $minutes min';
  static const empty = 'No scores yet.';
  static const emptyLine = 'Take an exam and you could be first here.';
  static const loadFailed = "Can't load the leaderboard.";
  static const checkConnection = 'Check your connection.';
  static const retry = 'Try again';
}

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key, required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(leaderboardProvider(subject.id));
    final entries = value.valueOrNull;
    return LeaderboardView(
      subject: subject,
      entries: entries,
      failed: value.hasError && entries == null,
      onBack: () => context.pop(),
      onRetry: () => ref.invalidate(leaderboardProvider(subject.id)),
    );
  }
}

/// What the leaderboard looks like, from plain data: a podium for the top
/// three, then everyone else in rows.
class LeaderboardView extends StatelessWidget {
  const LeaderboardView({
    super.key,
    required this.subject,
    required this.entries,
    required this.failed,
    required this.onBack,
    required this.onRetry,
  });

  final Subject subject;

  /// Best first; null while loading.
  final List<LeaderboardEntry>? entries;
  final bool failed;
  final VoidCallback onBack;
  final VoidCallback onRetry;

  static String nameOf(LeaderboardEntry e) =>
      e.username != null && e.username!.isNotEmpty
          ? '@${e.username}'
          : e.fullName;

  @override
  Widget build(BuildContext context) {
    final list = entries;
    final children = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: RoundBackButton(onTap: onBack),
      ),
      const SizedBox(height: 18),
      OneLineText(
        subject.code,
        style: AppTypography.brand(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        LeaderboardCopy.title,
        style: AppTypography.brand(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
          color: Pastels.ink,
        ),
      ),
      const SizedBox(height: 20),
    ];

    if (list == null && failed) {
      children.add(
        HistoryMessage(
          pose: CloudPose.sad,
          text: LeaderboardCopy.loadFailed,
          line: LeaderboardCopy.checkConnection,
          button: LeaderboardCopy.retry,
          onTap: onRetry,
        ),
      );
    } else if (list == null) {
      children.add(
        const SkeletonShimmer(
          child: Column(
            children: [
              Skeleton(height: 210, radius: 28),
              SizedBox(height: 16),
              SkeletonRow(circle: 44),
              SizedBox(height: 10),
              SkeletonRow(circle: 44),
              SizedBox(height: 10),
              SkeletonRow(circle: 44),
            ],
          ),
        ),
      );
    } else if (list.isEmpty) {
      children.add(
        const HistoryMessage(
          pose: CloudPose.wave,
          text: LeaderboardCopy.empty,
          line: LeaderboardCopy.emptyLine,
        ),
      );
    } else {
      children.add(_Podium(top: list.take(3).toList()));
      for (var i = 3; i < list.length; i++) {
        children.add(const SizedBox(height: 10));
        children.add(_Row(rank: i + 1, entry: list[i]));
      }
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
          child: ListView(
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
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name, required this.pastel, this.size = 44});

  final String name;
  final Pastel pastel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = name.replaceFirst('@', '').trim();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: pastel.fill,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Center(
        child: Text(
          t.isEmpty ? '?' : t.characters.first.toUpperCase(),
          style: AppTypography.brand(
            fontSize: size * 0.4,
            fontWeight: FontWeight.w900,
            color: pastel.deep,
          ),
        ),
      ),
    );
  }
}

/// Second, first, third, standing on steps of different heights.
class _Podium extends StatelessWidget {
  const _Podium({required this.top});

  final List<LeaderboardEntry> top;

  @override
  Widget build(BuildContext context) {
    Widget spot(int rank, double step, Pastel p) {
      if (rank > top.length) return const Expanded(child: SizedBox.shrink());
      final e = top[rank - 1];
      final name = LeaderboardView.nameOf(e);
      return Expanded(
        child: Semantics(
          label: '$rank. $name, ${e.score}%',
          excludeSemantics: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (rank == 1)
                const AppIcon(
                  HugeIcons.strokeRoundedCrown,
                  size: 26,
                  color: Color(0xFFEAB308),
                )
              else
                const SizedBox(height: 26),
              const SizedBox(height: 4),
              _Initial(name: name, pastel: p, size: rank == 1 ? 64 : 52),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: OneLineText(
                  name,
                  alignment: Alignment.center,
                  style: AppTypography.brand(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Pastels.ink,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: step,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: p.fill,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$rank',
                        style: AppTypography.brand(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: p.deep,
                        ),
                      ),
                      Text(
                        '${e.score}%',
                        style: AppTypography.brand(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Pastels.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 250,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            spot(2, 96, Pastels.sky),
            spot(1, 124, Pastels.butter),
            spot(3, 76, Pastels.mint),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.rank, required this.entry});

  final int rank;
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final name = LeaderboardView.nameOf(entry);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6E9F0)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: AppTypography.brand(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Pastels.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _Initial(name: name, pastel: Pastels.at(rank)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OneLineText(
                  name,
                  style: AppTypography.brand(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Pastels.ink,
                  ),
                ),
                OneLineText(
                  LeaderboardCopy.detail(entry.totalQuestions, entry.timeTaken),
                  style:
                      AppTypography.brand(fontSize: 12, color: Pastels.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.score}%',
            style: AppTypography.brand(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
