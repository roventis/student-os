import 'package:flutter/material.dart';

import '../../core/demo_data.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/demo_banner.dart';

/// Fast attendance marking for faculty (Phase 4 scope, local-only in
/// Phase 1). Tapping a class opens its student list; each student toggles
/// Present/Absent; Save confirms locally. Nothing is sent to a server yet —
/// official attendance is never overwritten by stale offline data.
class AttendanceMarkingScreen extends StatefulWidget {
  const AttendanceMarkingScreen({super.key});

  @override
  State<AttendanceMarkingScreen> createState() =>
      _AttendanceMarkingScreenState();
}

class _AttendanceMarkingScreenState extends State<AttendanceMarkingScreen> {
  String? _selectedClass;
  final Map<String, bool> _present = {
    for (final s in DemoData.classStudents) s.admissionNo: true,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mark attendance')),
      body: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DemoBanner(),
            const SizedBox(height: AppTokens.space16),
            Text(
              'Pick a class',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            ...DemoData.todaysClasses.map(
              (cls) => Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space8),
                child: AppCard(
                  onTap: () => setState(() {
                    _selectedClass = cls.subject;
                  }),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${cls.subject} · ${cls.start} – ${cls.end}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      RadioGroup<String>(
                        groupValue: _selectedClass,
                        onChanged: (value) => setState(() {
                          _selectedClass = value;
                        }),
                        child: Radio<String>(value: cls.subject),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_selectedClass != null) ...[
              const SizedBox(height: AppTokens.space16),
              Text(
                '$_selectedClass · ${DemoData.classStudents.length} students',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              Expanded(
                child: ListView.builder(
                  itemCount: DemoData.classStudents.length,
                  itemBuilder: (context, index) {
                    final student = DemoData.classStudents[index];
                    final isPresent = _present[student.admissionNo] ?? true;
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppTokens.space8),
                      child: ListTile(
                        title: Text(student.name),
                        subtitle: Text(student.admissionNo),
                        trailing: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: true, label: Text('Present')),
                            ButtonSegment(value: false, label: Text('Absent')),
                          ],
                          selected: {isPresent},
                          onSelectionChanged: (selection) {
                            setState(() {
                              _present[student.admissionNo] = selection.first;
                            });
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppTokens.space8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final presentCount = _present.values.where((v) => v).length;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Attendance saved locally (demo): '
                          '$presentCount/${DemoData.classStudents.length} '
                          'present in $_selectedClass. Syncs to the server '
                          'in Phase 2.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Save attendance'),
                ),
              ),
            ] else
              const Expanded(
                child: Center(
                  child: Text('Select a class above to mark attendance.'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
