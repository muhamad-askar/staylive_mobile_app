import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';

class ProfileHeaderCard extends StatelessWidget {
  final String name;
  final String userId;
  final String? avatarUrl;
  final String joinedText;
  final VoidCallback onCopyId;

  const ProfileHeaderCard({
    super.key,
    required this.name,
    required this.userId,
    required this.avatarUrl,
    required this.joinedText,
    required this.onCopyId,
  });

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: AppColors.softBlueBg,
            backgroundImage: hasAvatar ? NetworkImage(avatarUrl!) : null,
            child: !hasAvatar
                ? const Icon(
                    Icons.person_rounded,
                    size: 38,
                    color: AppColors.primaryBlue,
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: onCopyId,
                  borderRadius: BorderRadius.circular(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        userId,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.copy_rounded,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softBlueBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    joinedText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FollowedFriendsCard extends StatelessWidget {
  final List<dynamic> friends;
  final bool isLoading;
  final VoidCallback onTap;

  const FollowedFriendsCard({
    super.key,
    required this.friends,
    required this.isLoading,
    required this.onTap,
  });

  static const _circleColors = [
    Color(0xFFDBEAFE),
    Color(0xFFE2E8F0),
    Color(0xFFCFFAFE),
    Color(0xFFFCE7F3),
  ];

  static const _textColors = [
    Color(0xFF1D4ED8),
    Color(0xFF475569),
    Color(0xFF0E7490),
    Color(0xFFBE185D),
  ];

  String _initial(String name) =>
      name.trim().isEmpty ? '?' : name.trim().toUpperCase();

  @override
  Widget build(BuildContext context) {
    const double avatarSize = 36;
    const double step = 24;
    final displayCount = friends.length > 3 ? 3 : friends.length;
    final double stackWidth = displayCount > 0
        ? avatarSize + (displayCount - 1) * step
        : avatarSize;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            if (isLoading)
              const SizedBox(
                width: avatarSize,
                height: avatarSize,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (friends.isEmpty)
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: const BoxDecoration(
                  color: AppColors.softBlueBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.people_outline_rounded,
                  size: 20,
                  color: AppColors.primaryBlue,
                ),
              )
            else
              SizedBox(
                width: stackWidth,
                height: avatarSize,
                child: Stack(
                  children: List.generate(displayCount, (index) {
                    final friend = friends[index];
                    final friendName = (friend['name'] ?? 'Pengguna')
                        .toString();
                    final avatarUrl = friend['avatar_url']?.toString();
                    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;

                    return Positioned(
                      left: index * step,
                      child: Container(
                        width: avatarSize,
                        height: avatarSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _circleColors[index % _circleColors.length],
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: hasAvatar
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: Image.network(
                                  avatarUrl,
                                  width: avatarSize,
                                  height: avatarSize,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Text(
                                    _initial(friendName),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color:
                                          _textColors[index %
                                              _textColors.length],
                                    ),
                                  ),
                                ),
                              )
                            : Text(
                                _initial(friendName),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      _textColors[index % _textColors.length],
                                ),
                              ),
                      ),
                    );
                  }),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                friends.isEmpty
                    ? 'Teman Diikuti'
                    : 'Teman Diikuti (${friends.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class AchievementCard extends StatelessWidget {
  final int totalActiveDays;
  final int streakDays;

  const AchievementCard({
    super.key,
    this.totalActiveDays = 0,
    this.streakDays = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.show_chart_rounded,
                    size: 20,
                    color: AppColors.primaryBlue,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Rekor Pencapaian',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              Text(
                'Statistik Total',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  value: '$totalActiveDays',
                  valueColor: AppColors.textDark,
                  label: 'Total Hari\nAktif',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatBox(
                  value: '$streakDays Hari',
                  valueColor: AppColors.primaryBlue,
                  label: 'Streak Aktif',
                  showWatermarkIcon: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final Color valueColor;
  final String label;
  final bool showWatermarkIcon;

  const _StatBox({
    required this.value,
    required this.valueColor,
    required this.label,
    this.showWatermarkIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          if (showWatermarkIcon)
            Positioned(
              right: 2,
              top: 0,
              child: Icon(
                Icons.local_fire_department_rounded,
                size: 24,
                color: AppColors.primaryBlue.withValues(alpha: 0.14),
              ),
            ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: valueColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EditableFieldCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onEdit;

  const EditableFieldCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.iconCircleBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryBlue, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              color: AppColors.primaryBlue,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
