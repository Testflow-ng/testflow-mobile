import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/gamification/xp.dart';
import '../../core/models/exam.dart';
import '../../core/models/user.dart';
import '../../core/offline/offline_providers.dart';
import '../../core/offline/offline_sync.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/data_providers.dart';
import '../../core/providers/review_provider.dart';
import '../../core/providers/streak_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/share/share_invite.dart';
import '../../core/theme/theme.dart';
import '../../shared/widgets/app_icon.dart';
import '../../shared/widgets/one_line_text.dart';
import '../main/widgets/app_nav_bar.dart';
import '../subjects/subject_sheet.dart';
import 'profile_copy.dart';
import 'profile_sheets.dart';
import 'widgets/profile_list.dart';
import 'widgets/profile_top.dart';
import 'widgets/progress_card.dart';

/// Reads Profile's data and actions from the providers for [ProfileView].
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _uploading = false;
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  void _say(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _photo(User user) async {
    final hasPhoto = user.avatarUrl != null && user.avatarUrl!.isNotEmpty;
    final choice = await showProfileSheet<PhotoChoice>(
      context,
      PhotoSheet(hasPhoto: hasPhoto),
    );
    if (choice == null || !mounted) return;
    final auth = ref.read(authProvider.notifier);
    try {
      if (choice == PhotoChoice.remove) {
        setState(() => _uploading = true);
        await auth.removeAvatar();
      } else {
        // Small and square-ish on the phone already, so the upload stays
        // well under the server's 5 MB limit.
        final picked = await ImagePicker().pickImage(
          source: choice == PhotoChoice.camera
              ? ImageSource.camera
              : ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (picked == null || !mounted) return;
        setState(() => _uploading = true);
        await auth.uploadAvatar(picked.path);
      }
    } catch (_) {
      if (mounted) _say(ProfileCopy.photoFailed);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _open(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!opened && mounted) _say(ProfileCopy.linkFailed);
  }

  Future<void> _reminders(bool want) async {
    final settled =
        await ref.read(notificationsProvider.notifier).setEnabled(want);
    // The phone can refuse, and on iOS a second ask never shows a prompt.
    if (want && !settled && mounted) _say(ProfileCopy.remindersBlocked);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox.shrink();

    final sessions = ref.watch(sessionsProvider).valueOrNull?.value ??
        const <SessionSummary>[];
    final xp = Xp.forSessions(sessions);
    final banks = ref.watch(banksProvider);
    final sync = ref.watch(offlineSyncProvider);

    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, info) => ProfileView(
        user: user,
        uploading: _uploading,
        level: Xp.levelFor(xp),
        levelProgress: Xp.progressWithin(xp),
        xpToNext: Xp.xpUntilNextLevel(xp),
        streak: ref.watch(streakProvider),
        downloads: banks.banks.length,
        downloadsSize: banks.totalSizeLabel,
        waitingToUpload: sync.hasPending ? sync.pending : 0,
        reminders: ref.watch(notificationsProvider),
        version: info.data?.version,
        onPhoto: () => _photo(user),
        onName: () =>
            showProfileSheet<bool>(context, NameSheet(current: user.fullName)),
        onShare: () => shareInvite(context, user),
        onProgress: () => context.push(AppRoutes.achievements),
        onSubjects: () => showSubjectSheet(context),
        onDownloads: () => context.push(AppRoutes.offline),
        onReminders: _reminders,
        onPassword: () =>
            showProfileSheet<bool>(context, const PasswordSheet()),
        onLink: _open,
        onInvite: () => shareInvite(context, user),
        onRate: () => ref.read(reviewProvider.notifier).openStoreListing(),
        onSignOut: () => showProfileSheet<bool>(context, const SignOutSheet()),
        onDelete: () =>
            showProfileSheet<bool>(context, const DeleteAccountSheet()),
      ),
    );
  }
}

/// What Profile looks like, from plain data. Holds no app state.
class ProfileView extends StatelessWidget {
  const ProfileView({
    super.key,
    required this.user,
    required this.uploading,
    required this.level,
    required this.levelProgress,
    required this.xpToNext,
    required this.streak,
    required this.downloads,
    required this.downloadsSize,
    required this.waitingToUpload,
    required this.reminders,
    required this.version,
    required this.onPhoto,
    required this.onName,
    required this.onShare,
    required this.onProgress,
    required this.onSubjects,
    required this.onDownloads,
    required this.onReminders,
    required this.onPassword,
    required this.onLink,
    required this.onInvite,
    required this.onRate,
    required this.onSignOut,
    required this.onDelete,
  });

  final User user;
  final bool uploading;
  final int level;
  final double levelProgress;
  final int xpToNext;
  final int streak;
  final int downloads;
  final String downloadsSize;
  final int waitingToUpload;
  final bool reminders;
  final String? version;
  final VoidCallback onPhoto;
  final VoidCallback onName;
  final VoidCallback onShare;
  final VoidCallback onProgress;
  final VoidCallback onSubjects;
  final VoidCallback onDownloads;
  final ValueChanged<bool> onReminders;
  final VoidCallback onPassword;

  /// Opens a support or legal link in the browser or mail app.
  final ValueChanged<String> onLink;
  final VoidCallback onInvite;
  final VoidCallback onRate;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subjects = user.pinnedSubjects.length;
    final v = version;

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
              24,
              20,
              24 + AppNavBar.reservedFor(context),
            ),
            children: [
              ProfileTop(
                fullName: user.fullName,
                username: user.username,
                avatarUrl: user.avatarUrl,
                busy: uploading,
                onPhoto: onPhoto,
                onName: onName,
                onShare: onShare,
              ),
              const SizedBox(height: 26),
              ProgressCard(
                level: level,
                progress: levelProgress,
                xpToNext: xpToNext,
                streak: streak,
                onTap: onProgress,
              ),
              const SizedBox(height: 16),
              ProfileList(
                rows: [
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedBook02,
                    pastel: Pastels.lavender,
                    label: ProfileCopy.mySubjects,
                    line: subjects == 0
                        ? ProfileCopy.pickSubjects
                        : ProfileCopy.subjectCount(subjects),
                    onTap: onSubjects,
                  ),
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedDownload04,
                    pastel: Pastels.mint,
                    label: ProfileCopy.downloads,
                    line: downloads == 0
                        ? ProfileCopy.downloadsEmpty
                        : ProfileCopy.downloadsLine(downloads, downloadsSize),
                    badge: waitingToUpload,
                    onTap: onDownloads,
                  ),
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedNotification03,
                    pastel: Pastels.butter,
                    label: ProfileCopy.reminders,
                    line: ProfileCopy.remindersLine,
                    switchValue: reminders,
                    onSwitch: onReminders,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ProfileList(
                rows: [
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedLockPassword,
                    pastel: Pastels.sky,
                    label: ProfileCopy.changePassword,
                    onTap: onPassword,
                  ),
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedUserAdd01,
                    pastel: Pastels.mint,
                    label: ProfileCopy.invite,
                    onTap: onInvite,
                  ),
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedStar,
                    pastel: Pastels.butter,
                    label: ProfileCopy.rate,
                    onTap: onRate,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ProfileList(
                rows: [
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedHelpCircle,
                    pastel: Pastels.lavender,
                    label: ProfileCopy.support,
                    line: ProfileCopy.supportLine,
                    onTap: () => onLink(AppLinks.supportEmail),
                  ),
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedShield01,
                    pastel: Pastels.mint,
                    label: ProfileCopy.privacy,
                    onTap: () => onLink(AppLinks.privacy),
                  ),
                  ProfileRow(
                    icon: HugeIcons.strokeRoundedFile01,
                    pastel: Pastels.sky,
                    label: ProfileCopy.terms,
                    onTap: () => onLink(AppLinks.terms),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: onSignOut,
                  icon: const AppIcon(
                    HugeIcons.strokeRoundedLogout01,
                    size: 19,
                    color: Pastels.ink,
                  ),
                  label: Text(
                    ProfileCopy.signOut,
                    style: AppTypography.brand(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Pastels.ink,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    side: const BorderSide(color: Color(0xFFDCE3EE)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: onDelete,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    shape: const StadiumBorder(),
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(
                    ProfileCopy.deleteAccount,
                    style: AppTypography.brand(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ),
              if (v != null && v.isNotEmpty)
                OneLineText(
                  ProfileCopy.version(v),
                  alignment: Alignment.center,
                  style: AppTypography.brand(
                    fontSize: 12,
                    color: Pastels.muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
