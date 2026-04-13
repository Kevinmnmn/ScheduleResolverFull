import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_schedule_service.dart';
import '../main.dart';

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final aiService = Provider.of<AiScheduleService>(context);
    final analysis = aiService.currentAnalysis;

    if (analysis == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: Text('No data available', style: TextStyle(color: AppColors.textSecondary))),
      );
    }

    final sections = [
      _SectionData('Detected Conflicts',    analysis.conflicts,           Icons.warning_amber_rounded,     AppColors.danger,  const Color(0xFFFFF0F0)),
      _SectionData('Ranked Tasks',          analysis.rankedTasks,         Icons.format_list_numbered_rounded, AppColors.accent, const Color(0xFFEDF7F1)),
      _SectionData('Recommended Schedule',  analysis.recommendedSchedule, Icons.calendar_today_rounded,    AppColors.success, const Color(0xFFE8F5ED)),
      _SectionData('Explanation',           analysis.explanation,         Icons.lightbulb_outline_rounded, AppColors.warning, const Color(0xFFFFF8EC)),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 24, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('AI Recommendation',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        Text('Optimized for your day',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 18),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Sections ─────────────────────────────────────────
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                itemCount: sections.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) => _SectionCard(data: sections[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionData {
  final String title, content;
  final IconData icon;
  final Color accentColor, bgColor;
  const _SectionData(this.title, this.content, this.icon, this.accentColor, this.bgColor);
}

class _SectionCard extends StatefulWidget {
  final _SectionData data;
  const _SectionCard({required this.data});
  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return Container(
      decoration: BoxDecoration(
        color: d.bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: d.accentColor.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: d.accentColor.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          // Header
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: d.accentColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(d.icon, color: d.accentColor, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(d.title,
                        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary, fontSize: 15)),
                  ),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary, size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Collapsible content
          AnimatedCrossFade(
            firstChild: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: d.accentColor.withOpacity(0.15), height: 1),
                  const SizedBox(height: 14),
                  Text(
                    d.content.isEmpty ? 'No information available.' : d.content,
                    style: TextStyle(color: AppColors.textPrimary.withOpacity(0.85), fontSize: 14, height: 1.75),
                  ),
                ],
              ),
            ),
            secondChild: const SizedBox(width: double.infinity),
            crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}