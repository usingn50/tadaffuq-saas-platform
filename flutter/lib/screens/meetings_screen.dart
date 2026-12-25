import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class MeetingsScreen extends StatelessWidget {
  final AppState state;
  const MeetingsScreen({super.key, required this.state});

  Future<void> _showForm(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: 'الأحد 10:00 صباحاً');
    final attendeesCtrl = TextEditingController(text: state.userName ?? '');
    final notesCtrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('اجتماع جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'عنوان الاجتماع')),
              const SizedBox(height: 12),
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'الموعد')),
              const SizedBox(height: 12),
              TextField(controller: attendeesCtrl, decoration: const InputDecoration(labelText: 'الحضور')),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'محضر الاجتماع'),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
        ],
      ),
    );
    if (saved != true || titleCtrl.text.trim().isEmpty) return;
    await state.addMeeting(Meeting(
      orgId: state.orgId,
      title: titleCtrl.text.trim(),
      dateText: dateCtrl.text.trim(),
      attendees: attendeesCtrl.text.trim(),
      notes: notesCtrl.text.trim(),
      summary: '',
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: state.meetings.isEmpty
          ? const EmptyState('لا توجد اجتماعات بعد', icon: Icons.event_outlined)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.meetings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final meeting = state.meetings[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.event_outlined),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(meeting.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700, fontSize: 16)),
                            ),
                            Text(meeting.dateText,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('الحضور: ${meeting.attendees}'),
                        const SizedBox(height: 6),
                        Text(meeting.notes),
                        if (meeting.summary.isNotEmpty) ...[
                          const Divider(height: 24),
                          Row(
                            children: [
                              Icon(Icons.auto_awesome,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 6),
                              const Text('ملخص ذكي',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(meeting.summary),
                        ],
                        const SizedBox(height: 10),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FilledButton.tonalIcon(
                            onPressed: state.can(Permission.manageMeetings)
                                ? () => state.summarizeMeeting(meeting)
                                : null,
                            icon: const Icon(Icons.auto_awesome, size: 18),
                            label: Text(meeting.summary.isEmpty
                                ? 'تلخيص الاجتماع'
                                : 'إعادة التلخيص'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: state.can(Permission.manageMeetings)
          ? FloatingActionButton.extended(
              onPressed: () => _showForm(context),
              icon: const Icon(Icons.add),
              label: const Text('اجتماع جديد'),
            )
          : null,
    );
  }
}
