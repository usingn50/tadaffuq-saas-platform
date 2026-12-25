import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class TasksScreen extends StatefulWidget {
  final AppState state;
  const TasksScreen({super.key, required this.state});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _filter = 'الكل';

  AppState get state => widget.state;

  Future<void> _showForm({TaskItem? existing}) async {
    if (state.projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أنشئ مشروعاً أولاً قبل إضافة مهمة')),
      );
      return;
    }
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final dueCtrl = TextEditingController(text: existing?.dueDate ?? '2027-06-01');
    var projectId = existing?.projectId ?? state.projects.first.id!;
    var status = existing?.status ?? 'جديدة';
    var priority = existing?.priority ?? 'متوسطة';
    var assignee = existing?.assignee ?? state.members.first.name;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'مهمة جديدة' : 'تعديل المهمة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'عنوان المهمة'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'الوصف'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: projectId,
                  decoration: const InputDecoration(labelText: 'المشروع'),
                  items: state.projects
                      .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                      .toList(),
                  onChanged: (v) => setLocal(() => projectId = v ?? projectId),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: assignee,
                  decoration: const InputDecoration(labelText: 'المسند إليه'),
                  items: state.members
                      .map((m) => DropdownMenuItem(value: m.name, child: Text(m.name)))
                      .toList(),
                  onChanged: (v) => setLocal(() => assignee = v ?? assignee),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: status,
                        decoration: const InputDecoration(labelText: 'الحالة'),
                        items: kTaskStatuses
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) => setLocal(() => status = v ?? status),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: priority,
                        decoration: const InputDecoration(labelText: 'الأولوية'),
                        items: kPriorities
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) => setLocal(() => priority = v ?? priority),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dueCtrl,
                  decoration: const InputDecoration(
                      labelText: 'تاريخ الاستحقاق (YYYY-MM-DD)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (saved != true || titleCtrl.text.trim().isEmpty) return;
    final task = TaskItem(
      id: existing?.id,
      orgId: state.orgId,
      projectId: projectId,
      title: titleCtrl.text.trim(),
      description: descCtrl.text.trim(),
      status: status,
      priority: priority,
      assignee: assignee,
      dueDate: dueCtrl.text.trim(),
    );
    if (existing == null) {
      await state.addTask(task);
    } else {
      await state.updateTask(task);
    }
  }

  String? _nextStatus(String status) {
    final i = kTaskStatuses.indexOf(status);
    if (i < 0 || i >= kTaskStatuses.length - 1) return null;
    return kTaskStatuses[i + 1];
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'الكل'
        ? state.tasks
        : state.tasks.where((t) => t.status == _filter).toList();
    return Scaffold(
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                for (final f in ['الكل', ...kTaskStatuses]) ...[
                  ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState('لا توجد مهام بهذه الحالة', icon: Icons.assignment_outlined)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final task = filtered[i];
                      final next = _nextStatus(task.status);
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(task.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700, fontSize: 16)),
                                  ),
                                  StatusChip(task.status),
                                ],
                              ),
                              if (task.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(task.description),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 14,
                                runSpacing: 6,
                                children: [
                                  PriorityChip(task.priority),
                                  Text('المشروع: ${state.projectName(task.projectId)}',
                                      style: Theme.of(context).textTheme.bodySmall),
                                  Text('المسؤول: ${task.assignee}',
                                      style: Theme.of(context).textTheme.bodySmall),
                                  Text('الاستحقاق: ${task.dueDate}',
                                      style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
                              const Divider(height: 22),
                              Row(
                                children: [
                                  if (next != null && state.can(Permission.manageTasks))
                                    FilledButton.tonalIcon(
                                      onPressed: () => state.moveTask(task, next),
                                      icon: const Icon(Icons.arrow_forward, size: 18),
                                      label: Text('نقل إلى: $next'),
                                    )
                                  else
                                    const Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.green),
                                        SizedBox(width: 6),
                                        Text('مكتملة'),
                                      ],
                                    ),
                                  const Spacer(),
                                  if (state.can(Permission.manageTasks))
                                    IconButton(
                                    tooltip: 'تعديل',
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _showForm(existing: task),
                                  ),
                                  if (state.can(Permission.deleteTasks))
                                    IconButton(
                                      tooltip: 'حذف',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => state.deleteTask(task.id!),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: state.can(Permission.manageTasks)
          ? FloatingActionButton.extended(
        onPressed: () => _showForm(),
        icon: const Icon(Icons.add),
        label: const Text('مهمة جديدة'),
      )
          : null,
    );
  }
}
