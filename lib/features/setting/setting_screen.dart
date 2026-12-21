import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/setting/providers/settings_provider.dart';
import 'package:staylive_mobile_app/features/setting/widgets/settings_dialogs.dart';
import 'package:staylive_mobile_app/features/setting/widgets/settings_section_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isPrivacyExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthProvider>().user?.id;
      if (userId != null) {
        context.read<SettingsProvider>().fetchSettings(userId);
      }
    });
  }

  Future<void> _selectDndSchedule(SettingsProvider settings) async {
    final picked = await showDndScheduleDialog(
      context,
      currentSchedule: settings.dndSchedule,
    );
    if (picked != null) {
      await settings.setDndSchedule(picked);
    }
  }

  Future<void> _selectLanguage(SettingsProvider settings) async {
    final picked = await showLanguageDialog(
      context,
      currentCode: settings.selectedLanguageCode,
    );
    if (picked != null) {
      await settings.setLanguage(code: picked.code, label: picked.label);
    }
  }

  void _togglePrivacyOption(
    SettingsProvider settings,
    String key,
    bool? value,
  ) {
    if (value == null) return;
    settings.togglePrivacyOption(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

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
                  onTap: () => _selectDndSchedule(settings),
                  subtitle: Text(
                    settings.dndSchedule,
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
                            settings.privacySummary,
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
                      children: settings.privacyChecks.entries
                          .map(
                            (entry) => CheckboxListTile(
                              value: entry.value,
                              onChanged: (val) =>
                                  _togglePrivacyOption(settings, entry.key, val),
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
                  onTap: () => _selectLanguage(settings),
                  subtitle: Text(
                    settings.selectedLanguageLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        settings.selectedLanguageCode,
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
