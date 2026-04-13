import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../services/ai_schedule_service.dart';
import '../models/task_model.dart';
import '../main.dart';
import 'recommendation_screen.dart';
import 'task_input_screen.dart';

class DashboardScreens extends StatelessWidget {
  const DashboardScreens({super.key});

  Color _categoryColor(String category) {
    switch (category) {
      case 'Class':    return AppColors.catClass;
      case 'Study':    return AppColors.catStudy;
      case 'Org Work': return AppColors.catOrg;
      case 'Rest':     return AppColors.catRest;
      default:         return AppColors.catOther;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Class':    return Icons.school_rounded;
      case 'Study':    return Icons.menu_book_rounded;
      case 'Org Work': return Icons.groups_rounded;
      case 'Rest':     return Icons.self_improvement_rounded;
      default:         return Icons.task_alt_rounded;
    }
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String _monthName(int m) =>
      ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];

  PageRouteBuilder _slideRoute(Widget page) => PageRouteBuilder(
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) => SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
    transitionDuration: const Duration(milliseconds: 350),
  );

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context);
    final aiService = Provider.of<AiScheduleService>(context);

    final sortedTask = List<TaskModel>.from(scheduleProvider.task);
    sortedTask.sort((a, b) => a.startTime.hour.compareTo(b.startTime.hour));

    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good morning' : now.hour < 17 ? 'Good afternoon' : 'Good evening';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(greeting,
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary, letterSpacing: 0.5)),
                      const SizedBox(height: 4),
                      Text('Your Schedule',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary, height: 1.1)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [BoxShadow(color: AppColors.accentLight.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Text('${now.day} ${_monthName(now.month)}',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Stat Chips ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Row(
                children: [
                  _StatChip(
                    label: '${sortedTask.length}',
                    sublabel: 'Tasks',
                    icon: Icons.checklist_rounded,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    label: sortedTask.isEmpty
                        ? '0h'
                        : '${sortedTask.fold(0.0, (s, t) => s + t.estimatedEffortHours).toStringAsFixed(1)}h',
                    sublabel: 'Effort',
                    icon: Icons.timer_outlined,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  _StatChip(
                    label: sortedTask.isEmpty
                        ? '-'
                        : sortedTask.map((t) => t.urgency).reduce((a, b) => a > b ? a : b).toString(),
                    sublabel: 'Max urgency',
                    icon: Icons.bolt_rounded,
                    color: AppColors.warning,
                  ),
                ],
              ),
            ),

            // ── AI Banner ──────────────────────────────────────────
            if (aiService.currentAnalysis != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: GestureDetector(
                  onTap: () => Navigator.push(context, _slideRoute(const RecommendationScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.accent.withOpacity(0.18), AppColors.accentLight.withOpacity(0.35)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.accent.withOpacity(0.35)),
                      boxShadow: [BoxShadow(color: AppColors.accentLight.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.15), shape: BoxShape.circle),
                          child: Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('AI Recommendation Ready',
                                  style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary, fontSize: 14)),
                              Text('Tap to view your optimized schedule',
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.accent),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Error Banner ───────────────────────────────────────
            if (aiService.errorMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.danger.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 18),
                      const SizedBox(width: 10),
                      Expanded(child: Text(aiService.errorMessage!,
                          style: TextStyle(color: AppColors.danger, fontSize: 13))),
                    ],
                  ),
                ),
              ),

            // ── Section Label ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text("Today's Tasks",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary, letterSpacing: 0.4)),
            ),

            // ── Task List ──────────────────────────────────────────
            Expanded(
              child: sortedTask.isEmpty
                  ? _EmptyState()
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 110),
                itemCount: sortedTask.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final task = sortedTask[index];
                  final color = _categoryColor(task.category);
                  return Dismissible(
                    key: Key(task.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(Icons.delete_sweep_rounded, color: AppColors.danger),
                    ),
                    onDismissed: (_) => scheduleProvider.removeTask(task.id),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                        boxShadow: [BoxShadow(color: AppColors.accentLight.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        children: [
                          // Color accent bar
                          Container(
                            width: 4, height: 72,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                            child: Icon(_categoryIcon(task.category), color: color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(task.title,
                                    style: TextStyle(fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary, fontSize: 15),
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Icon(Icons.access_time_rounded, size: 12, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text('${_formatTime(task.startTime)} – ${_formatTime(task.endTime)}',
                                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                          color: color.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(6)),
                                      child: Text(task.category,
                                          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _UrgencyDots(urgency: task.urgency),
                              const SizedBox(height: 2),
                              Text('U${task.urgency}',
                                  style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(width: 14),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // ── FABs ───────────────────────────────────────────────────
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: sortedTask.isEmpty
          ? FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, _slideRoute(const TaskInputScreen())),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add First Task', style: TextStyle(fontWeight: FontWeight.w600)),
      )
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            FloatingActionButton(
              heroTag: 'add',
              onPressed: () => Navigator.push(context, _slideRoute(const TaskInputScreen())),
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.accent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.cardBorder)),
              child: const Icon(Icons.add_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FloatingActionButton.extended(
                heroTag: 'ai',
                onPressed: aiService.isLoading
                    ? null
                    : () => aiService.analyzeSchedule(scheduleProvider.task),
                backgroundColor: aiService.isLoading ? AppColors.accentLight : AppColors.accent,
                foregroundColor: Colors.white,
                elevation: 0,
                icon: aiService.isLoading
                    ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.auto_fix_high_rounded),
                label: Text(
                  aiService.isLoading ? 'Analyzing…' : 'Resolve with AI',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets ─────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label, sublabel;
  final IconData icon;
  final Color color;
  const _StatChip({required this.label, required this.sublabel, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: [BoxShadow(color: AppColors.accentLight.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontSize: 15)),
                Text(sublabel, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UrgencyDots extends StatelessWidget {
  final int urgency;
  const _UrgencyDots({required this.urgency});

  @override
  Widget build(BuildContext context) {
    final color = urgency >= 4 ? AppColors.danger : urgency == 3 ? AppColors.warning : AppColors.success;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) => Container(
        width: 4, height: 4,
        margin: const EdgeInsets.only(left: 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: i < urgency ? color : color.withOpacity(0.18),
        ),
      )),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Icon(Icons.event_note_rounded, size: 48, color: AppColors.accent.withOpacity(0.6)),
          ),
          const SizedBox(height: 20),
          Text('No tasks yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text('Tap the button below to add\nyour first task for the day',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }
}