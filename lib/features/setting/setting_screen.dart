import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/services/preferences_service.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';
import 'package:staylive_mobile_app/features/setting/widgets/settings_dialogs.dart';
import 'package:staylive_mobile_app/features/setting/widgets/settings_section_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PreferencesService _prefs = PreferencesService.instance;

  bool isPrivacyExpanded = false;
  late String dndSchedule;
  late Map<String, bool> privacyChecks;
  late String selectedLanguageCode;
  late String selectedLanguageLabel;

  @override
  void initState() {
    super.initState();
    dndSchedule = _prefs.getDndSchedule();
    privacyChecks = _prefs.getPrivacyChecks();
    final lang = _prefs.getLanguage();
    selectedLanguageCode = lang.code;
    selectedLanguageLabel = lang.label;
  }

  String get _privacySummary {
    final active = privacyChecks.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
    if (active.isEmpty) return 'Belum ada opsi dipilih';
    return active.join(', ');
  }

  Future<void> _selectDndSchedule() async {
    final picked = await showDndScheduleDialog(
      context,
      currentSchedule: dndSchedule,
    );
    if (picked != null) {
      setState(() => dndSchedule = picked);
      await _prefs.setDndSchedule(picked);
    }
  }

  Future<void> _selectLanguage() async {
    final picked = await showLanguageDialog(
      context,
      currentCode: selectedLanguageCode,
    );
    if (picked != null) {
      setState(() {
        selectedLanguageCode = picked.code;
        selectedLanguageLabel = picked.label;
      });
      await _prefs.setLanguage(code: picked.code, label: picked.label);
    }
  }

  void _togglePrivacyOption(String key, bool? value) {
    if (value == null) return;
    setState(() {
      if (key == 'Hanya Saya' && value) {
        for (final k in privacyChecks.keys) {
          privacyChecks[k] = k == 'Hanya Saya';
        }
      } else {
        privacyChecks[key] = value;
        if (value) privacyChecks['Hanya Saya'] = false;
      }
    });
    _prefs.setPrivacyChecks(privacyChecks);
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
            const SettingsSectionHeader(
              icon: Icons.schedule_rounded,
              title: 'Notifikasi',
            ),
            const SizedBox(height: 12),
            SettingsSectionCard(
              children: [
                SettingsTileRow(
                  icon: Icons.nights_stay_outlined,
                  title: 'Jangan Ganggu',
                  onTap: _selectDndSchedule,
                  subtitle: Text(
                    dndSchedule,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.tealText,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const SettingsSectionHeader(
              icon: Icons.lock_outline_rounded,
              title: 'Privasi & Preferensi',
            ),
            const SizedBox(height: 12),
            SettingsSectionCard(
              children: [
                SettingsTileRow(
                  icon: Icons.visibility_outlined,
                  title: 'Kelola Privasi',
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  onTap: () =>
                      setState(() => isPrivacyExpanded = !isPrivacyExpanded),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Row(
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
                  ),
                  trailing: Icon(
                    isPrivacyExpanded
                        ? Icons.expand_less_rounded
                        : Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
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
                              onChanged: (val) =>
                                  _togglePrivacyOption(entry.key, val),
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
                SettingsTileRow(
                  icon: Icons.language_rounded,
                  title: 'Bahasa Tampilan',
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(18),
                  ),
                  onTap: _selectLanguage,
                  subtitle: Text(
                    selectedLanguageLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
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
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
    );
  }
}
