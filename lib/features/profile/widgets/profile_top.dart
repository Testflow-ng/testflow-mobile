import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/one_line_text.dart';
import '../profile_copy.dart';

/// The top of Profile: a big round photo with a blue camera badge, the name
/// with a small pencil, the @username and a Share pill. Centred, Apple-style.
class ProfileTop extends StatelessWidget {
  const ProfileTop({
    super.key,
    required this.fullName,
    required this.username,
    required this.avatarUrl,
    required this.busy,
    required this.onPhoto,
    required this.onName,
    required this.onShare,
  });

  final String fullName;
  final String? username;
  final String? avatarUrl;

  /// True while a new photo is uploading.
  final bool busy;
  final VoidCallback onPhoto;
  final VoidCallback onName;
  final VoidCallback onShare;

  String get _initial {
    final t = fullName.trim();
    return t.isEmpty ? '?' : t.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    const size = 112.0;
    final letter = Container(
      color: Pastels.lavender.fill,
      alignment: Alignment.center,
      child: Text(
        _initial,
        style: AppTypography.brand(
          fontSize: 44,
          fontWeight: FontWeight.w900,
          color: Pastels.lavender.deep,
        ),
      ),
    );
    final url = avatarUrl;

    return Column(
      children: [
        Semantics(
          button: true,
          label: ProfileCopy.changePhoto,
          child: GestureDetector(
            onTap: busy ? null : onPhoto,
            child: SizedBox.square(
              dimension: size + 8,
              child: Stack(
                children: [
                  Container(
                    width: size + 8,
                    height: size + 8,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x14061633),
                          blurRadius: 18,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: url == null || url.isEmpty
                          ? letter
                          : Image.network(
                              url,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => letter,
                              loadingBuilder: (_, child, progress) =>
                                  progress == null ? child : letter,
                            ),
                    ),
                  ),
                  if (busy)
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color(0x66FFFFFF),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Center(
                        child: AppIcon(
                          HugeIcons.strokeRoundedCamera01,
                          size: 17,
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Semantics(
                button: true,
                label: ProfileCopy.editName,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: onName,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: OneLineText(
                            fullName,
                            alignment: Alignment.center,
                            style: AppTypography.brand(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.6,
                              color: Pastels.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const AppIcon(
                          HugeIcons.strokeRoundedPencilEdit02,
                          size: 18,
                          color: Pastels.muted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: onShare,
              tooltip: ProfileCopy.share,
              visualDensity: VisualDensity.compact,
              icon: const AppIcon(
                HugeIcons.strokeRoundedShare08,
                size: 18,
                color: Pastels.muted,
              ),
            ),
          ],
        ),
        if (username != null && username!.isNotEmpty) ...[
          const SizedBox(height: 2),
          OneLineText(
            '@$username',
            alignment: Alignment.center,
            style: AppTypography.brand(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Pastels.muted,
            ),
          ),
        ],
      ],
    );
  }
}
