import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:staylive_mobile_app/features/auth/providers/auth_provider.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/core/widgets/app_bar.dart';
import 'package:staylive_mobile_app/core/widgets/navigation_bar.dart';

import '../../core/services/habit_service.dart';
import 'widgets/widgets.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  DateTime _selectedDay = DateTime.now();
  List<HabitItem> _habits = [];
  bool _isLoading = false;
  int streakDays = 6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchHabits();
    });
  }

  String get _formattedSelectedDate =>
      DateFormat('yyyy-MM-dd').format(_selectedDay);

  bool get _isPastDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day,
    );
    return selected.isBefore(today);
  }

  bool get _isFutureDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day,
    );
    return selected.isAfter(today);
  }

  int get completedCount =>
      _habits.where((h) => h.status == HabitStatus.tercapai).length;
  double get progressValue =>
      _habits.isEmpty ? 0 : completedCount / _habits.length;
  int get progressPercent => (progressValue * 100).round();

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
    final user = context.read<AuthProvider>().user;
    if (user?.id == null) return;

    setState(() => _isLoading = true);
    try {
      final rawData = await HabitService.getHabits(
        userId: user!.id!,
        selectedDate: _formattedSelectedDate,
      );
      if (!mounted) return;
      setState(() {
        _habits = rawData.map((item) => HabitItem.fromJson(item)).toList();
      });
    } catch (e) {
      _showSnack('Gagal memuat habit: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleHabitStatus(HabitItem item) async {
    if (_isPastDate || _isFutureDate) return;

    final user = context.read<AuthProvider>().user;
    if (user?.id == null) return;

    final habitId = int.tryParse(item.id);
    if (habitId == null) return;

    final isCurrentlyDone = item.status == HabitStatus.tercapai;

    try {
      final bool success;
      if (!isCurrentlyDone) {
        final now = DateTime.now();
        final timeStr = DateFormat('HH:mm:ss').format(now);
        success = await HabitService.checkinTercapai(
          habitId: habitId,
          userId: user!.id!,
          logDate: _formattedSelectedDate,
          completedAt: timeStr,
        );
      } else {
        success = await HabitService.checkinBatal(
          habitId: habitId,
          userId: user!.id!,
          logDate: _formattedSelectedDate,
        );
      }

      if (success && mounted) {
        await _fetchHabits();
      } else {
        _showSnack('Gagal memperbarui status check-in.');
      }
    } catch (e) {
      _showSnack(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final userName = user?.name ?? 'Pengguna StayLive';
    final greeting = _getGreeting();

    return Scaffold(
      appBar: const CustomAppBar(),
      floatingActionButton: _isPastDate
          ? null
          : ElevatedButton(
              onPressed: () => AddHabitDialog.show(
                context,
                selectedDate: _formattedSelectedDate,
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
              initialSelectedDay: _selectedDay,
              onDayChanged: (newDate) {
                setState(() => _selectedDay = newDate);
                _fetchHabits();
              },
            ),
            const SizedBox(height: 14),
            HabitProgressCard(
              completedCount: completedCount,
              totalCount: _habits.length,
              progressPercent: progressPercent,
              progressValue: progressValue,
              streakDays: streakDays,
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
                if (_isLoading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_habits.isEmpty && !_isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    _isPastDate
                        ? 'Tidak dapat menambah habit di tanggal berlalu.'
                        : 'Belum ada kebiasaan untuk tanggal ini.',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              ..._habits.map(
                (habit) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HabitCard(
                    habit: habit,
                    isFutureDate: _isFutureDate,
                    onToggleStatus: () => _toggleHabitStatus(habit),
                    onTap: () => HabitDetailDialog.show(
                      context,
                      habit: habit,
                      selectedDay: _selectedDay,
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
