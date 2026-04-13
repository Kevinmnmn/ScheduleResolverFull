import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../main.dart';

class TaskInputScreen extends StatefulWidget {
  const TaskInputScreen({super.key});
  @override
  State<TaskInputScreen> createState() => _TaskInputScreenState();
}

class _TaskInputScreenState extends State<TaskInputScreen> {
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  String _category = 'Class';
  final DateTime _date = DateTime.now();
  var _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1);
  double _urgency = 3, _importance = 3, _effort = 1.0;
  String _energy = 'Medium';

  final List<String> _cats = ['Class', 'Org Work', 'Study', 'Rest', 'Other'];
  final List<String> _energies = ['Low', 'Medium', 'High'];

  final Map<String, IconData> _catIcons = {
    'Class': Icons.school_rounded,
    'Org Work': Icons.groups_rounded,
    'Study': Icons.menu_book_rounded,
    'Rest': Icons.self_improvement_rounded,
    'Other': Icons.task_alt_rounded,
  };

  final Map<String, Color> _catColors = {
    'Class':    AppColors.catClass,
    'Org Work': AppColors.catOrg,
    'Study':    AppColors.catStudy,
    'Rest':     AppColors.catRest,
    'Other':    AppColors.catOther,
  };

  final Map<String, IconData> _energyIcons = {
    'Low':    Icons.battery_1_bar_rounded,
    'Medium': Icons.battery_4_bar_rounded,
    'High':   Icons.battery_full_rounded,
  };

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.accent,
            onSurface: AppColors.textPrimary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => isStart ? _startTime = picked : _endTime = picked);
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Provider.of<ScheduleProvider>(context, listen: false).addTask(
        title: _title, category: _category, date: _date,
        startTime: _startTime, endTime: _endTime,
        urgency: _urgency.toInt(), importance: _importance.toInt(),
        estimatedEffortHours: _effort, energyLevel: _energy,
      );
      Navigator.pop(context);
    }
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  @override
  Widget build(BuildContext context) {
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
                  Text('New Task',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                ],
              ),
            ),

            // ── Form ─────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Task Title
                      _SectionLabel('Task Title'),
                      const SizedBox(height: 8),
                      TextFormField(
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'e.g. Review lecture notes',
                          hintStyle: TextStyle(color: AppColors.textSecondary),
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.cardBorder)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.cardBorder)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: AppColors.accent, width: 1.5)),
                          prefixIcon: Icon(Icons.edit_rounded, color: AppColors.textSecondary, size: 18),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Please enter a title' : null,
                        onSaved: (v) => _title = v!,
                      ),

                      const SizedBox(height: 24),

                      // Category
                      _SectionLabel('Category'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _cats.map((c) {
                          final selected = _category == c;
                          final color = _catColors[c]!;
                          return GestureDetector(
                            onTap: () => setState(() => _category = c),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: selected ? color.withOpacity(0.15) : AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: selected ? color : AppColors.cardBorder,
                                    width: selected ? 1.5 : 1),
                                boxShadow: selected
                                    ? [BoxShadow(color: color.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2))]
                                    : [],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(_catIcons[c], size: 15,
                                      color: selected ? color : AppColors.textSecondary),
                                  const SizedBox(width: 6),
                                  Text(c,
                                      style: TextStyle(
                                          color: selected ? color : AppColors.textSecondary,
                                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 24),

                      // Time
                      _SectionLabel('Time'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _TimeButton(label: 'Start', time: _formatTime(_startTime), onTap: () => _pickTime(true))),
                          const SizedBox(width: 10),
                          Expanded(child: _TimeButton(label: 'End', time: _formatTime(_endTime), onTap: () => _pickTime(false))),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Urgency
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        _SectionLabel('Urgency'),
                        _SliderBadge(
                          value: _urgency.round().toString(),
                          color: _urgency >= 4 ? AppColors.danger : _urgency == 3 ? AppColors.warning : AppColors.success,
                        ),
                      ]),
                      const SizedBox(height: 4),
                      _StyledSlider(
                        value: _urgency, min: 1, max: 5, divisions: 4,
                        onChanged: (v) => setState(() => _urgency = v),
                        activeColor: _urgency >= 4 ? AppColors.danger : _urgency == 3 ? AppColors.warning : AppColors.success,
                      ),
                      _SliderLabels(left: 'Low', right: 'High'),

                      const SizedBox(height: 20),

                      // Importance
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        _SectionLabel('Importance'),
                        _SliderBadge(value: _importance.round().toString(), color: AppColors.accent),
                      ]),
                      const SizedBox(height: 4),
                      _StyledSlider(
                        value: _importance, min: 1, max: 5, divisions: 4,
                        onChanged: (v) => setState(() => _importance = v),
                        activeColor: AppColors.accent,
                      ),
                      _SliderLabels(left: 'Low', right: 'High'),

                      const SizedBox(height: 20),

                      // Effort
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        _SectionLabel('Estimated Effort'),
                        _SliderBadge(value: '${_effort.toStringAsFixed(1)}h', color: AppColors.warning),
                      ]),
                      const SizedBox(height: 4),
                      _StyledSlider(
                        value: _effort, min: 0.5, max: 8, divisions: 15,
                        onChanged: (v) => setState(() => _effort = v),
                        activeColor: AppColors.warning,
                      ),
                      _SliderLabels(left: '0.5h', right: '8h'),

                      const SizedBox(height: 24),

                      // Energy Level
                      _SectionLabel('Energy Required'),
                      const SizedBox(height: 10),
                      Row(
                        children: _energies.map((e) {
                          final selected = _energy == e;
                          final colors = {
                            'Low': AppColors.success,
                            'Medium': AppColors.warning,
                            'High': AppColors.danger,
                          };
                          final color = colors[e]!;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: e != 'High' ? 8.0 : 0),
                              child: GestureDetector(
                                onTap: () => setState(() => _energy = e),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  decoration: BoxDecoration(
                                    color: selected ? color.withOpacity(0.12) : AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: selected ? color : AppColors.cardBorder,
                                        width: selected ? 1.5 : 1),
                                    boxShadow: selected
                                        ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 2))]
                                        : [],
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(_energyIcons[e],
                                          color: selected ? color : AppColors.textSecondary, size: 22),
                                      const SizedBox(height: 4),
                                      Text(e,
                                          style: TextStyle(
                                              color: selected ? color : AppColors.textSecondary,
                                              fontSize: 12,
                                              fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 36),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            shadowColor: AppColors.accent.withOpacity(0.4),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_circle_outline_rounded, size: 20),
                              SizedBox(width: 8),
                              Text('Add to Schedule',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helper Widgets ───────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
          color: AppColors.textSecondary, letterSpacing: 0.4));
}

class _SliderBadge extends StatelessWidget {
  final String value;
  final Color color;
  const _SliderBadge({required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
    child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13)),
  );
}

class _SliderLabels extends StatelessWidget {
  final String left, right;
  const _SliderLabels({required this.left, required this.right});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(left, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      Text(right, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
    ],
  );
}

class _StyledSlider extends StatelessWidget {
  final double value, min, max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final Color activeColor;
  const _StyledSlider({required this.value, required this.min, required this.max,
    required this.divisions, required this.onChanged, required this.activeColor});
  @override
  Widget build(BuildContext context) => SliderTheme(
    data: SliderTheme.of(context).copyWith(
      activeTrackColor: activeColor,
      thumbColor: activeColor,
      inactiveTrackColor: activeColor.withOpacity(0.15),
      overlayColor: activeColor.withOpacity(0.1),
      trackHeight: 4,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
    ),
    child: Slider(value: value, min: min, max: max, divisions: divisions, onChanged: onChanged),
  );
}

class _TimeButton extends StatelessWidget {
  final String label, time;
  final VoidCallback onTap;
  const _TimeButton({required this.label, required this.time, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [BoxShadow(color: AppColors.accentLight.withOpacity(0.3), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Icon(Icons.access_time_rounded, color: AppColors.accent, size: 18),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
            Text(time, style: TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
          ]),
        ],
      ),
    ),
  );
}