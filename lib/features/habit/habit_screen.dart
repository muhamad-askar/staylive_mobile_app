import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/features/habit/providers/habit_provider.dart';

import 'widgets/widgets.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchHabits();
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _fetchHabits() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    final error = await context.read<HabitProvider>().fetchHabits(userId);
    if (error != null) _showSnack(error);
  }

  Future<void> _toggleHabitStatus(HabitItem item) async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    final error = await context.read<HabitProvider>().toggleHabitStatus(
      item: item,
      userId: userId,
    );
    if (error != null) _showSnack(error);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final habitProvider = context.watch<HabitProvider>();
    final userName = user?.name ?? 'Pengguna StayLive';
    final greeting = _getGreeting();

    return Scaffold(
      appBar: const CustomAppBar(),
      floatingActionButton: habitProvider.isPastDate
          ? null
          : ElevatedButton(
              onPressed: () => AddHabitDialog.show(
                context,
                selectedDate: habitProvider.formattedSelectedDate,
                onSuccess: _fetchHabits,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                elevation: 4,
                padding: EdgeInsets.zero,
                minimumSize: const Size(56, 56),
                shape: const CircleBorder(),
              ),
              child: const Icon(Icons.add_rounded, size: 28),
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting, $userName',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            DynamicCalendarCard(
              initialSelectedDay: habitProvider.selectedDay,
              onDayChanged: (newDate) async {
                final userId = context.read<AuthProvider>().user?.id;
                final provider = context.read<HabitProvider>();
                await provider.selectDay(newDate, userId: userId);
                if (!mounted) return;
                final error = provider.errorMessage;
                if (error != null) _showSnack(error);
              },
            ),
            const SizedBox(height: 14),
            HabitProgressCard(
              completedCount: habitProvider.completedCount,
              totalCount: habitProvider.habits.length,
              progressPercent: habitProvider.progressPercent,
              progressValue: habitProvider.progressValue,
              streakDays: habitProvider.streakDays,
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jadwal Hari Ini',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                if (habitProvider.isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (habitProvider.habits.isEmpty && !habitProvider.isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    habitProvider.isPastDate
                        ? 'Tidak dapat menambah habit di tanggal berlalu.'
                        : 'Belum ada kebiasaan untuk tanggal ini.',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ...habitProvider.habits.map(
                (habit) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HabitCard(
                    habit: habit,
                    isFutureDate: habitProvider.isFutureDate,
                    onToggleStatus: () => _toggleHabitStatus(habit),
                    onTap: () => HabitDetailDialog.show(
                      context,
                      habit: habit,
                      selectedDay: habitProvider.selectedDay,
                      onSuccess: _fetchHabits,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 0),
    );
  }
}
