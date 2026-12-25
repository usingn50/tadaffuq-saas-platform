import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class ProjectsScreen extends StatelessWidget {
  final AppState state;
  const ProjectsScreen({super.key, required this.state});

  Future<void> _showForm(BuildContext context, {Project? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final dueCtrl = TextEditingController(text: existing?.dueDate ?? '2027-06-01');
    var status = existing?.status ?? 'جديدة';
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'مشروع جديد' : 'تعديل المشروع'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'اسم المشروع'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'الوصف'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dueCtrl,
                  decoration: const InputDecoration(
                      labelText: 'تاريخ الاستحقاق (YYYY-MM-DD)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'الحالة'),
                  items: kTaskStatuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setLocal(() => status = v ?? status),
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
    if (saved != true || nameCtrl.text.trim().isEmpty) return;
    final project = Project(
      id: existing?.id,
      orgId: state.orgId,
      name: nameCtrl.text.trim(),
      description: descCtrl.text.trim(),
      status: status,
      dueDate: dueCtrl.text.trim(),
    );
    if (existing == null) {
      await state.addProject(project);
    } else {
      await state.updateProject(project);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: state.projects.isEmpty
          ? const EmptyState('لا توجد مشاريع في هذه المؤسسة بعد', icon: Icons.folder_outlined)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.projects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final project = state.projects[i];
                final progress = state.projectProgress(project.id!);
                final taskCount =
                    state.tasks.where((t) => t.projectId == project.id).length;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(project.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                            ),
                            StatusChip(project.status),
                            if (state.canManageProjects)
                              PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    await _showForm(context, existing: project);
                                  } else if (v == 'delete' &&
                                      state.can(Permission.deleteProjects)) {
                                    await state.deleteProject(project.id!);
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                                  if (state.can(Permission.deleteProjects))
                                    const PopupMenuItem(value: 'delete', child: Text('حذف')),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(project.description),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(value: progress, minHeight: 7),
                        const SizedBox(height: 8),
                        Text(
                          'التقدم ${(progress * 100).round()}٪ • $taskCount مهمة • الاستحقاق ${project.dueDate}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: state.canManageProjects
          ? FloatingActionButton.extended(
              onPressed: () => _showForm(context),
              icon: const Icon(Icons.add),
              label: const Text('مشروع جديد'),
            )
          : null,
    );
  }
}
