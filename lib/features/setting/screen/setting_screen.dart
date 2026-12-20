import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/widgets/widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int navIndex = 3; // Aktif di tab Settings
  bool ringNotification = true;
  bool shareFavoritePlaces = true;
  String dndSchedule = 'Otomatis hening 22:00 – 06:00 WIB';
  String visibleToOption = 'Hanya Teman Disetujui (Aktif)';
  String selectedLanguageCode = 'ID';
  String selectedLanguageLabel = 'Bahasa Indonesia (Utama)';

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

  Future<void> _selectVisibleTo() async {
    final options = [
      'Hanya Teman Disetujui (Aktif)',
      'Anggota Grup BesokAja',
      'Hanya Saya',
    ];

    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Terlihat Oleh',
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
                      fontWeight: opt == visibleToOption
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: opt == visibleToOption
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
      setState(() => visibleToOption = picked);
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
            // Banner Staylive Premium
            const PremiumBanner(),
            const SizedBox(height: 22),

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
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Notifikasi Berdering',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                Switch(
                  value: ringNotification,
                  onChanged: (val) => setState(() => ringNotification = val),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryBlue,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          InkWell(
            onTap: _selectDndSchedule,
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
          // Terlihat Oleh
          InkWell(
            onTap: _selectVisibleTo,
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
                          'Terlihat Oleh',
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
                            Text(
                              visibleToOption,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.tealText,
                              ),
                            ),
                          ],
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
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Kelola Daftar Akun Terhubung
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Membuka daftar akun terhubung'),
                  backgroundColor: AppColors.primaryBlue,
                ),
              );
            },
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
                      Icons.groups_outlined,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Kelola Daftar Akun Terhubung',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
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
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Bagikan Tempat Favorit
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Bagikan Tempat Favorit',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Izinkan teman terhubung melihat tempat favorit Anda.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: shareFavoritePlaces,
                  onChanged: (val) => setState(() => shareFavoritePlaces = val),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryBlue,
                ),
              ],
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
                          'Bahasa Tampilan / Language',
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
