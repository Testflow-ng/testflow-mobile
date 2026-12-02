import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/cached_provider.dart';
import '../../core/theme/theme.dart';
import 'app_button.dart';
import 'mascot/flo.dart';
import 'skeleton.dart';

class AsyncView<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  /// Set this on a screen whose first load owns the whole viewport, and Flo
  /// waits with the student instead of a bare spinner. Leave it null inside a
  /// card or a list row, where a mascot is a full-screen answer to a small
  /// question.
  final String? loadingLabel;

  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.loadingLabel,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      loading: () => Center(
        child: loadingLabel == null
            ? const Padding(
                padding: EdgeInsets.all(AppDimens.space7),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : FloMessage(
                state: FloState.loading,
                title: loadingLabel!,
                size: 88,
                interactive: false,
              ),
      ),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: onRetry,
      ),
    );
  }
}

/// Something failed. Flo looks it, which is the point: a screen that has gone
/// wrong should not look identical to a screen that is merely empty.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        child: FloMessage(
          state: FloState.error,
          title: 'That did not load',
          body: message,
          // Grey, not the brand blue. A failure drawn in the primary colour
          // reads as a feature.
          color: theme.colorScheme.onSurface.withOpacity(0.45),
          action: onRetry == null
              ? null
              : AppButton(
                  label: 'Try again',
                  variant: AppButtonVariant.outline,
                  onPressed: onRetry,
                ),
        ),
      ),
    );
  }
}

/// Nothing here yet. Flo carries the state so the copy does not have to
/// apologise for it.
///
/// [state] is the whole vocabulary of this widget: `sleeping` for "nothing has
/// happened yet", `thinking` for "there is nothing to analyse", `greeting` for
/// "you could start now", `confused` for a dead end. Pick the one that matches
/// what the student is actually looking at.
class EmptyView extends StatelessWidget {
  final FloState state;
  final String title;
  final String message;
  final Widget? action;

  const EmptyView({
    super.key,
    this.state = FloState.sleeping,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: FloMessage(
          state: state,
          title: title,
          body: message,
          action: action,
        ),
      ),
    );
  }
}

/// [AsyncView] for a cache-first provider.
///
/// The difference that matters: a cached value is *data*, not loading. This
/// only ever shows a placeholder when nothing has been seen before, so the
/// second launch of the app paints real content on the first frame and the
/// student never watches a spinner for a list they already have.
///
/// When revalidation fails behind a cached value the rows stay put and a quiet
/// line appears above them. Throwing away good data because a refresh failed
/// is the worst of both: no content *and* no explanation.
class CachedView<T> extends StatelessWidget {
  final AsyncValue<Cached<T>> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  /// Shown on a genuinely cold first load. A skeleton shaped like the content
  /// beats a spinner; pass one that matches the screen.
  final Widget? skeleton;

  const CachedView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.skeleton,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (cached) {
        final content = builder(cached.value);
        if (cached.revalidationError == null) return content;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StaleBanner(cachedAt: cached.cachedAt),
            Expanded(child: content),
          ],
        );
      },
      loading: () => skeleton ?? const SkeletonList(),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: onRetry,
      ),
    );
  }
}

/// "Showing your last saved copy." Only appears when a refresh failed and
/// there is older data on screen.
class _StaleBanner extends StatelessWidget {
  final DateTime? cachedAt;

  const _StaleBanner({this.cachedAt});

  String get _age {
    if (cachedAt == null) return 'saved earlier';
    final minutes = DateTime.now().difference(cachedAt!).inMinutes;
    if (minutes < 1) return 'saved just now';
    if (minutes < 60) return 'saved $minutes min ago';
    final hours = minutes ~/ 60;
    if (hours < 24) return 'saved $hours hour${hours == 1 ? '' : 's'} ago';
    final days = hours ~/ 24;
    return 'saved $days day${days == 1 ? '' : 's'} ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenPadding,
        vertical: AppDimens.space2,
      ),
      color: AppColors.warning.withOpacity(0.10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.offline, size: 15, color: AppColors.warning),
          const SizedBox(width: AppDimens.space2),
          Expanded(
            child: Text(
              'Offline. Showing what was $_age.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
