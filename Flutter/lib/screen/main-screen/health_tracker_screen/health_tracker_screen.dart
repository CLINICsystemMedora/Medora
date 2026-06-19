import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _H {
  static const primary      = Color(0xFF0A6E6E);
  static const primaryLight = Color(0xFFE6F4F4);
  static const accent       = Color(0xFF00C2B2);
  static const surface      = Color(0xFFF7FAFA);
  static const textDark     = Color(0xFF0D1F22);
  static const textMid      = Color(0xFF4A6572);
  static const textLight    = Color(0xFF8FA9B2);
  static const divider      = Color(0xFFE3ECEE);
  static const shadow       = Color(0x14006060);
}

class HealthTrackerScreen extends StatefulWidget {
  static const routeName = "health_tracker";
  const HealthTrackerScreen({super.key});

  @override
  State<HealthTrackerScreen> createState() => _HealthTrackerScreenState();
}

class _HealthTrackerScreenState extends State<HealthTrackerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  int _steps     = 0;
  int _stepGoal  = 8000;
  int _waterMl   = 0;
  int _waterGoal = 2000;
  final List<_Medication> _meds = [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    final today = _todayKey();
    setState(() {
      _steps     = p.getInt('steps_$today')  ?? 0;
      _stepGoal  = p.getInt('step_goal')     ?? 8000;
      _waterMl   = p.getInt('water_$today')  ?? 0;
      _waterGoal = p.getInt('water_goal')    ?? 2000;
      final raw  = p.getStringList('meds')   ?? [];
      _meds.clear();
      for (final s in raw) {
        final parts = s.split('|');
        if (parts.length == 3) {
          _meds.add(_Medication(
            name:  parts[0], dose: parts[1], time: parts[2],
            taken: p.getBool('med_taken_${parts[0]}_$today') ?? false,
          ));
        }
      }
    });
  }

  Future<void> _save() async {
    final p     = await SharedPreferences.getInstance();
    final today = _todayKey();
    await p.setInt('steps_$today', _steps);
    await p.setInt('step_goal',    _stepGoal);
    await p.setInt('water_$today', _waterMl);
    await p.setInt('water_goal',   _waterGoal);
    await p.setStringList(
        'meds', _meds.map((m) => '${m.name}|${m.dose}|${m.time}').toList());
    for (final m in _meds) {
      await p.setBool('med_taken_${m.name}_$today', m.taken);
    }
  }

  String _todayKey() {
    final n = DateTime.now();
    return '${n.year}_${n.month}_${n.day}';
  }

  void _addSteps(int n) {
    setState(() => _steps = (_steps + n).clamp(0, 99999));
    _save();
  }

  void _addWater(int ml) {
    setState(() => _waterMl = (_waterMl + ml).clamp(0, 9999));
    _save();
  }

  void _toggleMed(int i) {
    setState(() => _meds[i] = _meds[i].copyWith(taken: !_meds[i].taken));
    _save();
  }

  void _deleteMed(int i) {
    setState(() => _meds.removeAt(i));
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _H.surface,
      body: Column(children: [
        _buildHeader(context, l10n),
        Expanded(
          child: TabBarView(
            controller: _tab,
            children: [
              _buildStepsTab(l10n),
              _buildWaterTab(l10n),
              _buildMedsTab(l10n),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    return Container(
      color: _H.primary,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 12, 20, 0),
      child: Column(children: [
        Row(children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(l10n.healthTracker,
                style: const TextStyle(
                    color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.w800, letterSpacing: -0.3)),
          ),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.favorite_rounded,
                color: Colors.pinkAccent, size: 20),
          ),
        ]),
        const SizedBox(height: 14),
        Container(
          height: 40,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12)),
          child: TabBar(
            controller: _tab,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10)),
            labelColor: _H.primary,
            unselectedLabelColor: Colors.white,
            labelStyle: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 12.5),
            tabs: [
              Tab(text: l10n.tabSteps),
              Tab(text: l10n.tabWater),
              Tab(text: l10n.tabMeds),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildStepsTab(AppLocalizations l10n) {
    final pct  = (_steps / _stepGoal).clamp(0.0, 1.0);
    final done = _steps >= _stepGoal;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        const SizedBox(height: 8),
        _circleProgress(
          percent: pct,
          center: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$_steps',
                style: const TextStyle(
                    fontSize: 36, fontWeight: FontWeight.w900,
                    color: _H.textDark, letterSpacing: -1)),
            Text(l10n.steps,
                style: const TextStyle(
                    fontSize: 14, color: _H.textMid,
                    fontWeight: FontWeight.w500)),
          ]),
          color: done ? Colors.green : _H.primary,
          goalLabel: l10n.goalSteps(_stepGoal),
          goalAchieved: l10n.goalAchieved,
          done: done,
        ),
        const SizedBox(height: 24),
        _sectionLabel(l10n.quickAdd),
        const SizedBox(height: 12),
        Row(children: [
          _quickBtn("+100",         () => _addSteps(100)),
          const SizedBox(width: 10),
          _quickBtn("+500",         () => _addSteps(500)),
          const SizedBox(width: 10),
          _quickBtn("+1000",        () => _addSteps(1000)),
          const SizedBox(width: 10),
          _quickBtn(l10n.reset, () {
            setState(() => _steps = 0); _save();
          }, danger: true),
        ]),
        const SizedBox(height: 24),
        _statsRow([
          _Stat(l10n.statCalories,
              "${(_steps * 0.04).toStringAsFixed(0)} kcal",
              Icons.local_fire_department_rounded, Colors.orange),
          _Stat(l10n.statDistance,
              "${(_steps * 0.0008).toStringAsFixed(2)} km",
              Icons.route_rounded, _H.primary),
          _Stat(l10n.statActive,
              "${(_steps ~/ 1000)} min",
              Icons.timer_rounded, Colors.blue),
        ]),
        const SizedBox(height: 24),
        _goalCard(
          label:  l10n.dailyStepGoal,
          value:  _stepGoal,
          icon:   Icons.flag_rounded,
          editLabel: l10n.edit,
          onEdit: () => _showGoalDialog(
            title:   l10n.setStepGoal,
            current: _stepGoal,
            unit:    l10n.steps,
            cancelLabel: l10n.cancel,
            saveLabel:   l10n.save,
            onSave:  (v) { setState(() => _stepGoal = v); _save(); },
          ),
        ),
      ]),
    );
  }

  Widget _buildWaterTab(AppLocalizations l10n) {
    final pct  = (_waterMl / _waterGoal).clamp(0.0, 1.0);
    final done = _waterMl >= _waterGoal;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        const SizedBox(height: 8),
        _circleProgress(
          percent: pct,
          center: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${_waterMl}ml',
                style: const TextStyle(
                    fontSize: 30, fontWeight: FontWeight.w900,
                    color: _H.textDark, letterSpacing: -1)),
            Text(l10n.ofWater,
                style: const TextStyle(
                    fontSize: 13, color: _H.textMid,
                    fontWeight: FontWeight.w500)),
          ]),
          color: done ? Colors.green : Colors.blue,
          goalLabel: l10n.goalWater(_waterGoal),
          goalAchieved: l10n.goalAchieved,
          done: done,
        ),
        const SizedBox(height: 24),
        _sectionLabel(l10n.addWater),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.5,
          children: [
            _cupBtn("☕ 150ml", 150),
            _cupBtn("🥤 250ml", 250),
            _cupBtn("🍵 300ml", 300),
            _cupBtn("🧃 350ml", 350),
            _cupBtn("🫗 500ml", 500),
            _cupBtn("🚰 ${l10n.reset}", 0, reset: true),
          ],
        ),
        const SizedBox(height: 24),
        _goalCard(
          label:  l10n.dailyWaterGoal,
          value:  _waterGoal,
          icon:   Icons.water_drop_rounded,
          suffix: "ml",
          editLabel: l10n.edit,
          onEdit: () => _showGoalDialog(
            title:   l10n.setWaterGoal,
            current: _waterGoal,
            unit:    "ml",
            cancelLabel: l10n.cancel,
            saveLabel:   l10n.save,
            onSave:  (v) { setState(() => _waterGoal = v); _save(); },
          ),
        ),
      ]),
    );
  }

  Widget _buildMedsTab(AppLocalizations l10n) {
    return Column(children: [
      if (_meds.isEmpty)
        Expanded(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 80, height: 80,
                decoration: const BoxDecoration(
                    color: _H.primaryLight, shape: BoxShape.circle),
                child: const Icon(Icons.medication_rounded,
                    color: _H.primary, size: 36),
              ),
              const SizedBox(height: 16),
              Text(l10n.noMedsAdded,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: _H.textDark)),
              const SizedBox(height: 6),
              Text(l10n.noMedsSubtitle,
                  style: const TextStyle(
                      fontSize: 13.5, color: _H.textMid)),
            ]),
          ),
        )
      else
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            itemCount: _meds.length,
            itemBuilder: (_, i) => _medCard(i, l10n),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SizedBox(
          width: double.infinity, height: 52,
          child: ElevatedButton.icon(
            onPressed: () => _showAddMedSheet(l10n),
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
            label: Text(l10n.addMedication,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15,
                    fontWeight: FontWeight.w700)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _H.primary, elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _medCard(int i, AppLocalizations l10n) {
    final m = _meds[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: m.taken
            ? Border.all(color: Colors.green.withOpacity(0.4)) : null,
        boxShadow: const [
          BoxShadow(color: _H.shadow, blurRadius: 8, offset: Offset(0, 3))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
                color: m.taken
                    ? Colors.green.withOpacity(0.1)
                    : _H.primaryLight,
                borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.medication_rounded,
                color: m.taken ? Colors.green : _H.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.name,
                  style: TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w700,
                      color: _H.textDark,
                      decoration: m.taken
                          ? TextDecoration.lineThrough
                          : TextDecoration.none)),
              const SizedBox(height: 2),
              Text("${m.dose}  ·  ${m.time}",
                  style: const TextStyle(
                      fontSize: 12.5, color: _H.textMid)),
            ],
          )),
          GestureDetector(
            onTap: () => _toggleMed(i),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                  color: m.taken ? Colors.green : _H.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: m.taken ? Colors.green : _H.divider)),
              child: Icon(
                  m.taken ? Icons.check_rounded : Icons.circle_outlined,
                  color: m.taken ? Colors.white : _H.textLight,
                  size: 16),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _deleteMed(i),
            child: Container(
              width: 32, height: 32,
              decoration: const BoxDecoration(
                  color: Color(0xFFFFF0F0), shape: BoxShape.circle),
              child: const Icon(Icons.delete_outline_rounded,
                  color: Colors.redAccent, size: 16),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _circleProgress({
    required double percent,
    required Widget center,
    required Color color,
    required String goalLabel,
    required String goalAchieved,
    required bool done,
  }) {
    return Column(children: [
      Stack(alignment: Alignment.center, children: [
        SizedBox(
          width: 200, height: 200,
          child: CircularProgressIndicator(
            value: percent, strokeWidth: 14,
            backgroundColor: _H.divider, color: color,
            strokeCap: StrokeCap.round,
          ),
        ),
        center,
      ]),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (done) ...[
          const Icon(Icons.check_circle_rounded,
              color: Colors.green, size: 18),
          const SizedBox(width: 6),
        ],
        Text(
            done ? goalAchieved : goalLabel,
            style: TextStyle(
                fontSize: 13.5,
                color: done ? Colors.green : _H.textMid,
                fontWeight: FontWeight.w600)),
      ]),
    ]);
  }

  Widget _sectionLabel(String label) {
    return Row(children: [
      Container(width: 4, height: 16,
          decoration: BoxDecoration(
              color: _H.accent, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(
          fontSize: 14, fontWeight: FontWeight.w700, color: _H.textDark)),
    ]);
  }

  Widget _quickBtn(String label, VoidCallback onTap,
      {bool danger = false}) {
    return Expanded(child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
            color: danger ? const Color(0xFFFFF0F0) : _H.primaryLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: danger
                    ? Colors.redAccent.withOpacity(0.3)
                    : _H.primary.withOpacity(0.2))),
        child: Center(child: Text(label,
            style: TextStyle(
                color: danger ? Colors.redAccent : _H.primary,
                fontWeight: FontWeight.w700, fontSize: 13))),
      ),
    ));
  }

  Widget _cupBtn(String label, int ml, {bool reset = false}) {
    return GestureDetector(
      onTap: () {
        if (reset) { setState(() => _waterMl = 0); _save(); }
        else { _addWater(ml); }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: _H.shadow, blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
        child: Center(child: Text(label,
            style: TextStyle(
                fontSize: 12.5, fontWeight: FontWeight.w700,
                color: reset ? Colors.redAccent : Colors.blue))),
      ),
    );
  }

  Widget _statsRow(List<_Stat> stats) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: _H.shadow, blurRadius: 10, offset: Offset(0, 3))
        ],
      ),
      child: Row(children: stats.map((s) {
        final isLast = s == stats.last;
        return Expanded(child: Row(children: [
          Expanded(child: Column(children: [
            Icon(s.icon, color: s.color, size: 20),
            const SizedBox(height: 6),
            Text(s.value,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800,
                    color: _H.textDark)),
            const SizedBox(height: 2),
            Text(s.label,
                style: const TextStyle(
                    fontSize: 11, color: _H.textLight,
                    fontWeight: FontWeight.w500)),
          ])),
          if (!isLast)
            Container(width: 1, height: 40, color: _H.divider),
        ]));
      }).toList()),
    );
  }

  Widget _goalCard({
    required String label, required int value,
    required IconData icon, required VoidCallback onEdit,
    required String editLabel, String suffix = "",
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: _H.shadow, blurRadius: 8, offset: Offset(0, 3))
        ],
      ),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
              color: _H.primaryLight, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: _H.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(
                fontSize: 13, color: _H.textMid, fontWeight: FontWeight.w500)),
            Text("$value$suffix", style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w800, color: _H.textDark)),
          ],
        )),
        GestureDetector(
          onTap: onEdit,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: _H.primaryLight,
                borderRadius: BorderRadius.circular(10)),
            child: Text(editLabel, style: const TextStyle(
                color: _H.primary, fontSize: 13, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }

  void _showGoalDialog({
    required String title, required int current,
    required String unit, required void Function(int) onSave,
    required String cancelLabel, required String saveLabel,
  }) {
    final ctrl = TextEditingController(text: '$current');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(
            fontWeight: FontWeight.w700, color: _H.textDark)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
              suffix: Text(unit),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12))),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(cancelLabel,
                  style: const TextStyle(color: _H.textMid))),
          ElevatedButton(
              onPressed: () {
                final v = int.tryParse(ctrl.text);
                if (v != null && v > 0) onSave(v);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _H.primary, elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(saveLabel,
                  style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  void _showAddMedSheet(AppLocalizations l10n) {
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController();
    final timeCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
                decoration: BoxDecoration(
                    color: _H.divider,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Text(l10n.addMedication,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800,
                    color: _H.textDark)),
            const SizedBox(height: 20),
            _sheetField(nameCtrl, l10n.medName,
                Icons.medication_rounded),
            const SizedBox(height: 12),
            _sheetField(doseCtrl, l10n.medDose,
                Icons.science_rounded),
            const SizedBox(height: 12),
            _sheetField(timeCtrl, l10n.medTime,
                Icons.access_time_rounded),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.isNotEmpty) {
                    setState(() => _meds.add(_Medication(
                      name:  nameCtrl.text,
                      dose:  doseCtrl.text.isEmpty ? "-" : doseCtrl.text,
                      time:  timeCtrl.text.isEmpty ? "-" : timeCtrl.text,
                      taken: false,
                    )));
                    _save();
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _H.primary, elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(l10n.addMedication,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _sheetField(TextEditingController ctrl, String label, IconData icon) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(fontSize: 14.5, color: _H.textDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: _H.textLight, fontSize: 13.5),
        prefixIcon: Icon(icon, color: _H.textLight, size: 20),
        filled: true, fillColor: _H.surface,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _H.divider)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _H.divider)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _H.primary, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _Medication {
  final String name, dose, time;
  final bool taken;
  const _Medication({
    required this.name, required this.dose,
    required this.time, required this.taken});
  _Medication copyWith({bool? taken}) =>
      _Medication(name: name, dose: dose, time: time,
          taken: taken ?? this.taken);
}

class _Stat {
  final String label, value;
  final IconData icon;
  final Color color;
  const _Stat(this.label, this.value, this.icon, this.color);
}