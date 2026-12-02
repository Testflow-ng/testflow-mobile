import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/subject.dart';
import '../../core/providers/api_providers.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/cloud_mascot.dart';
import '../../shared/widgets/cloud_sheet.dart';
import '../../shared/widgets/one_line_text.dart';
import '../auth/widgets/auth_inputs.dart';
import '../../shared/widgets/skeleton.dart';

class SubjectCopy {
  SubjectCopy._();

  static const title = 'Pick your subjects';
  static const editTitle = 'Your subjects';
  static const lead = "Choose what you're studying. You can change it later.";
  static const next = 'Continue';
  static String nextWith(int n) => 'Continue with $n';
  static const save = 'Save';
  static const pickOne = 'Pick at least one subject.';
  static const saveFailed = "Couldn't save your subjects. Try again.";
  static const search = 'Search subjects';
  static const noMatch = 'Nothing matches that.';
  static const loadFailed = "Can't load subjects. Check your connection.";
  static const retry = 'Try again';
}

/// A department (MTH, CHM...) and its courses. Picking it pins every course.
class SubjectGroup {
  const SubjectGroup({required this.prefix, required this.courses});

  final String prefix;
  final List<Subject> courses;

  List<String> get ids => courses.map((c) => c.id).toList();
}

List<SubjectGroup> groupSubjects(List<Subject> subjects) {
  final byPrefix = <String, List<Subject>>{};
  for (final subject in subjects) {
    byPrefix.putIfAbsent(subjectPrefix(subject.code), () => []).add(subject);
  }
  final prefixes = byPrefix.keys.toList()..sort();
  return [
    for (final prefix in prefixes)
      SubjectGroup(
        prefix: prefix,
        courses: byPrefix[prefix]!..sort((a, b) => a.code.compareTo(b.code)),
      ),
  ];
}

/// Setup step 2 of 2: the subject sheet on the cloud sky, which stays until
/// at least one subject is saved.
class SubjectSetupScreen extends StatelessWidget {
  const SubjectSetupScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const CloudSkyPage(sheet: SubjectPicker(setup: true));
}

/// Change subjects later, from Home, Profile, Settings or Practice. Optional,
/// so it can be dragged away (RULE.md MOBILE-8).
Future<void> showSubjectSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    // The root navigator, or the shell's floating nav bar covers the sheet.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x6B061633),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: const SingleChildScrollView(child: SubjectPicker(setup: false)),
    ),
  );
}

class SubjectPicker extends ConsumerStatefulWidget {
  const SubjectPicker({super.key, required this.setup});

  /// True during first-time setup (step 2 of 2, can't be skipped).
  final bool setup;

  @override
  ConsumerState<SubjectPicker> createState() => _SubjectPickerState();
}

class _SubjectPickerState extends ConsumerState<SubjectPicker> {
  late final Set<String> _selected = {
    ...?ref.read(authProvider).user?.pinnedSubjects,
  };
  final _search = TextEditingController();
  String _query = '';
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _isPicked(SubjectGroup g) => g.ids.every(_selected.contains);

  void _toggle(SubjectGroup g) => setState(() {
        _problem = null;
        _isPicked(g) ? _selected.removeAll(g.ids) : _selected.addAll(g.ids);
      });

  int _pickedCount(List<SubjectGroup> groups) => groups.where(_isPicked).length;

  Future<void> _save() async {
    if (_busy) return;
    if (_selected.isEmpty) {
      setState(() => _problem = SubjectCopy.pickOne);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _problem = null;
    });
    final pinned = ref.read(authProvider).user?.pinnedSubjects ?? const [];
    final repo = ref.read(subjectRepositoryProvider);
    try {
      final changes = {
        ..._selected.where((id) => !pinned.contains(id)),
        ...pinned.where((id) => !_selected.contains(id)),
      };
      for (final id in changes) {
        await repo.togglePin(id);
      }
      await ref.read(authProvider.notifier).refreshMe();
      if (!mounted) return;
      if (widget.setup) {
        final verified = ref.read(authProvider).user?.isEmailVerified ?? true;
        context.go(verified ? AppRoutes.home : AppRoutes.verifyEmail);
      } else {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _problem = error is ApiException && error.isNetwork
              ? SubjectCopy.loadFailed
              : SubjectCopy.saveFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider);
    final groups = groupSubjects(subjects.valueOrNull?.value ?? const []);

    return CloudSheet(
      title: widget.setup ? SubjectCopy.title : SubjectCopy.editTitle,
      lead: SubjectCopy.lead,
      pose: CloudPose.think,
      step: widget.setup ? 2 : null,
      steps: widget.setup ? 2 : null,
      handle: !widget.setup,
      child: groups.isEmpty
          ? _LoadingOrError(
              failed: subjects.hasError,
              onRetry: () => ref.read(subjectsProvider.notifier).refresh(),
            )
          : _picker(groups),
    );
  }

  Widget _picker(List<SubjectGroup> groups) {
    final needle = _query.trim().toUpperCase();
    final shown = needle.isEmpty
        ? groups
        : groups
            .where(
              (g) =>
                  g.prefix.contains(needle) ||
                  g.courses.any(
                    (c) =>
                        c.code.toUpperCase().contains(needle) ||
                        c.title.toUpperCase().contains(needle),
                  ),
            )
            .toList();
    final count = _pickedCount(groups);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_problem != null) FormProblem(message: _problem!),
        PillField(
          controller: _search,
          hint: SubjectCopy.search,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 14),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: OneLineText(
              SubjectCopy.noMatch,
              alignment: Alignment.center,
              style: AppTypography.brand(
                fontSize: 14,
                color: const Color(0xFF6B7385),
              ),
            ),
          )
        else
          // However many departments the database returns, the chips scroll
          // inside this box, so the sheet and its button stay on screen.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.3,
            ),
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final g in shown)
                    _SubjectChip(
                      group: g,
                      picked: _isPicked(g),
                      onTap: () => _toggle(g),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 22),
        SubmitPill(
          label: widget.setup
              ? (count == 0 ? SubjectCopy.next : SubjectCopy.nextWith(count))
              : SubjectCopy.save,
          onPressed: _save,
          busy: _busy,
        ),
      ],
    );
  }
}

class _SubjectChip extends StatelessWidget {
  const _SubjectChip({
    required this.group,
    required this.picked,
    required this.onTap,
  });

  final SubjectGroup group;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = picked ? Colors.white : const Color(0xFF14161C);
    return Semantics(
      button: true,
      selected: picked,
      label: '${group.prefix}, ${group.courses.map((c) => c.code).join(', ')}',
      child: Material(
        color: picked ? AppColors.primary : const Color(0xFFF6F8FB),
        shape: StadiumBorder(
          side: BorderSide(
            color: picked ? AppColors.primary : const Color(0xFFDCE3EE),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 48,
            constraints: const BoxConstraints(minWidth: 84),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (picked) ...[
                  AppIcon(
                    HugeIcons.strokeRoundedTick02,
                    size: 18,
                    strokeWidth: 2.2,
                    color: fg,
                  ),
                  const SizedBox(width: 6),
                ],
                ExcludeSemantics(
                  child: Text(
                    group.prefix,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTypography.brand(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingOrError extends StatelessWidget {
  const _LoadingOrError({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!failed) {
      return const SizedBox(
        height: 120,
        child: SkeletonShimmer(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Skeleton(width: 90, height: 44, radius: 22),
              Skeleton(width: 120, height: 44, radius: 22),
              Skeleton(width: 80, height: 44, radius: 22),
              Skeleton(width: 110, height: 44, radius: 22),
              Skeleton(width: 96, height: 44, radius: 22),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FormProblem(message: SubjectCopy.loadFailed),
        SubmitPill(label: SubjectCopy.retry, onPressed: onRetry),
      ],
    );
  }
}
