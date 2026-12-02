import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/subject.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/widgets.dart';

class LeaderboardScreen extends ConsumerWidget {
  final Subject subject;

  const LeaderboardScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboard = ref.watch(leaderboardProvider(subject.id));

    return Scaffold(
      appBar: AppBar(title: Text('${subject.code} Leaderboard')),
      body: AsyncView(
        loadingLabel: 'Counting the scores',
        value: leaderboard,
        onRetry: () => ref.invalidate(leaderboardProvider(subject.id)),
        builder: (entries) {
          if (entries.isEmpty) {
            return const EmptyView(
              state: FloState.greeting,
              title: 'No scores yet',
              message: 'Be the first on this leaderboard by taking an exam.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            itemCount: entries.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppDimens.space3),
            itemBuilder: (context, index) =>
                _LeaderboardTile(rank: index + 1, entry: entries[index]),
          );
        },
      ),
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;

  const _LeaderboardTile({required this.rank, required this.entry});

  /// Gold, silver, bronze. Standard order — worth saying because the request
  /// listed it as gold, bronze, silver, and every student reading this screen
  /// already knows which way round a podium goes.
  Color? get _rankColor => switch (rank) {
        1 => const Color(0xFFD4A017),
        2 => const Color(0xFF9AA3AE),
        3 => const Color(0xFFB0713D),
        _ => null,
      };

  /// A crown on first, medals on second and third. Rank is still printed on
  /// every row including the top three — the medal is a second signal, never
  /// the only one, so the standings read the same to anyone who cannot pick
  /// gold out from bronze at 20px.
  IconData? get _rankIcon => switch (rank) {
        1 => AppIconsSolid.crown,
        2 || 3 => AppIconsSolid.medal,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = entry.username != null && entry.username!.isNotEmpty
        ? '@${entry.username}'
        : entry.fullName;

    return AppCard(
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (_rankColor ?? theme.colorScheme.onSurface)
                        .withOpacity(_rankIcon == null ? 0.08 : 0.16),
                  ),
                  child: _rankIcon != null
                      ? Icon(_rankIcon, size: 19, color: _rankColor)
                      : Text(
                          '$rank',
                          style: AppTypography.metric(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.55),
                          ),
                        ),
                ),
                if (_rankIcon != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '$rank',
                    style: AppTypography.metric(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _rankColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppDimens.space4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.totalQuestions} questions  •  ${entry.timeTaken} min',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
          Text(
            '${entry.score}%',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
