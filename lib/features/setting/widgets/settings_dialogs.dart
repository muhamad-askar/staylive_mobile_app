import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';

Future<String?> showDndScheduleDialog(
  BuildContext context, {
  required String currentSchedule,
}) {
  const options = [
    'Otomatis hening 22:00 – 06:00 WIB',
    'Otomatis hening 23:00 – 05:30 WIB',
    'Nonaktif',
  ];

  return showDialog<String>(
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
                    fontWeight: opt == currentSchedule
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: opt == currentSchedule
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
}

Future<({String code, String label})?> showLanguageDialog(
  BuildContext context, {
  required String currentCode,
}) {
  const langs = [
    (code: 'ID', label: 'Bahasa Indonesia (Utama)'),
    (code: 'EN', label: 'English (United States)'),
  ];

  return showDialog<({String code, String label})>(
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
                  '${item.label} (${item.code})',
                  style: TextStyle(
                    fontWeight: item.code == currentCode
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: item.code == currentCode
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
}
