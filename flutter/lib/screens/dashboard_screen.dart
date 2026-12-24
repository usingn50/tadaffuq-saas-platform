import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatelessWidget {
  final AppState state;
  final void Function(int tab) goToTab;
  const DashboardScreen({super.key, required this.state, required this.goToTab});

  @override
  Widget build(BuildContext context) {
    final critical = state.tasks
        .where((t) => t.priority == 'حرجة' && t.status != 'مكتملة')
        .length;
    final recent = state.tasks.take(4).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('مرحباً، ${state.userName ?? ''}',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${state.role} — ${state.organization.name} (${state.organization.sector})',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            KpiCard(label: 'مشاريع نشطة', value: '${state.projects.length}', icon: Icons.folder_outlined),
            KpiCard(label: 'مهام', value: '${state.tasks.length}', icon: Icons.assignment_outlined),
            KpiCard(
              label: 'نسبة الإنجاز',
              value: '${(state.completionRatio * 100).round()}٪',
              icon: Icons.trending_up,
            ),
            KpiCard(label: 'مهام حرجة مفتوحة', value: '$critical', icon: Icons.warning_amber_outlined),
          ],
        ),
        const SectionTitle('صحة المؤسسة'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: state.healthScore / 100,
                        strokeWidth: 8,
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                      Center(
                        child: Text('${state.healthScore}',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'درجة محسوبة من نسبة إنجاز المهام وعدد المهام الحرجة المفتوحة في ${state.organization.name}.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        SectionTitle(
          'أحدث المهام',
          action: TextButton(
            onPressed: () => goToTab(2),
            child: const Text('كل المهام'),
          ),
        ),
        if (recent.isEmpty)
          const EmptyState('لا توجد مهام بعد في هذه المؤسسة')
        else
          for (final task in recent) ...[
            Card(
              child: ListTile(
                leading: Icon(
                  task.status == 'مكتملة'
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: statusColor(context, task.status),
                ),
                title: Text(task.title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                    '${state.projectName(task.projectId)} • ${task.assignee} • ${task.dueDate}'),
                trailing: StatusChip(task.status),
              ),
            ),
            const SizedBox(height: 8),
          ],
        const SectionTitle('حالة كل مؤسسة'),
        for (final org in kOrganizations) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.business_outlined),
              title: Text(org.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(org.sector),
              trailing: org.id == state.orgId
                  ? const StatusChip('قيد التنفيذ')
                  : TextButton(
                      onPressed: () => state.switchOrganization(org.id),
                      child: const Text('تبديل'),
                    ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
