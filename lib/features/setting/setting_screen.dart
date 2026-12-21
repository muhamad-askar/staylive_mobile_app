import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int navIndex = 3; // Aktif di tab Settings
  bool ringNotification = true;
  bool shareFavoritePlaces = true;
  bool isPrivacyExpanded = false;
  String dndSchedule = 'Otomatis hening 22:00 – 06:00 WIB';

  final Map<String, bool> privacyChecks = {
    'Hanya Teman Disetujui (Aktif)': true,
    'Anggota Grup BesokAja': false,
    'Hanya Saya': false,
  };

  String selectedLanguageCode = 'ID';
  String selectedLanguageLabel = 'Bahasa Indonesia (Utama)';

  String get _privacySummary {
    final active = privacyChecks.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    if (active.isEmpty) return 'Belum ada opsi dipilih';
    return active.join(', ');
  }

  Future<void> _selectDndSchedule() async {
    final options = [
      'Otomatis hening 22:00 – 06:00 WIB',
      'Otomatis hening 23:00 – 05:30 WIB',
      'Nonaktif',
    ];

    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Jadwal Jangan Ganggu',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        children: options
            .map(
              (opt) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, opt),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    opt,
                    style: TextStyle(
                      fontWeight: opt == dndSchedule
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: opt == dndSchedule
                          ? AppColors.primaryBlue
                          : AppColors.textDark,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );

    if (picked != null) {
      setState(() => dndSchedule = picked);
    }
  }

  Future<void> _selectLanguage() async {
    final langs = [
      ('ID', 'Bahasa Indonesia (Utama)'),
      ('EN', 'English (United States)'),
    ];

    final picked = await showDialog<(String, String)>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Bahasa Tampilan / Language',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        children: langs
            .map(
              (item) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, item),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    '${item.$2} (${item.$1})',
                    style: TextStyle(
                      fontWeight: item.$1 == selectedLanguageCode
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: item.$1 == selectedLanguageCode
                          ? AppColors.primaryBlue
                          : AppColors.textDark,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );

    if (picked != null) {
      setState(() {
        selectedLanguageCode = picked.$1;
        selectedLanguageLabel = picked.$2;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian Notifikasi
            const Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 20,
                  color: AppColors.primaryBlue,
                ),
                SizedBox(width: 8),
                Text(
                  'Notifikasi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildNotificationCard(),
            const SizedBox(height: 22),

            // Bagian Privasi & Preferensi
            const Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: AppColors.primaryBlue,
                ),
                SizedBox(width: 8),
                Text(
                  'Privasi & Preferensi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildPrivacyCard(),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildNotificationCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: _selectDndSchedule,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.iconCircleBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.nights_stay_outlined,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Jangan Ganggu',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dndSchedule,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.tealText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          // Kelola Privasi (Checkbox muncul saat diklik)
          InkWell(
            onTap: () =>
                setState(() => isPrivacyExpanded = !isPrivacyExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.iconCircleBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.visibility_outlined,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kelola Privasi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.tealText,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _privacySummary,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.tealText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isPrivacyExpanded
                        ? Icons.expand_less_rounded
                        : Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
          if (isPrivacyExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: privacyChecks.entries
                    .map(
                      (entry) => CheckboxListTile(
                        value: entry.value,
                        onChanged: (val) {
                          if (val == null) return;
                          setState(() {
                            if (entry.key == 'Hanya Saya' && val) {
                              for (final k in privacyChecks.keys) {
                                privacyChecks[k] = k == 'Hanya Saya';
                              }
                            } else {
                              privacyChecks[entry.key] = val;
                              if (val) {
                                privacyChecks['Hanya Saya'] = false;
                              }
                            }
                          });
                        },
                        activeColor: AppColors.primaryBlue,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Bahasa Tampilan / Language
          InkWell(
            onTap: _selectLanguage,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.iconCircleBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.language_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bahasa Tampilan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedLanguageLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    selectedLanguageCode,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
