import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../widgets/common.dart';

/// بحث شامل داخل المؤسسة الحالية: مشاريع، مهام، اجتماعات، أعضاء.
class SearchScreen extends StatefulWidget {
  final AppState state;
  const SearchScreen({super.key, required this.state});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  bool _matches(String text) =>
      _query.isEmpty || text.toLowerCase().contains(_query.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final projects = state.projects
        .where((p) => _matches(p.name) || _matches(p.description))
        .toList();
    final tasks = state.tasks
        .where((t) =>
            _matches(t.title) || _matches(t.description) || _matches(t.assignee))
        .toList();
    final meetings = state.meetings
        .where((m) => _matches(m.title) || _matches(m.notes))
        .toList();
    final members = state.members.where((m) => _matches(m.name)).toList();
    final total = projects.length + tasks.length + meetings.length + members.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          autofocus: false,
          decoration: const InputDecoration(
            hintText: 'ابحث في مشاريع ومهام واجتماعات وأعضاء المؤسسة…',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: 8),
        Text(
          _query.isEmpty
              ? 'كل محتوى ${state.organization.name}'
              : '$total نتيجة عن «$_query»',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (total == 0)
          const EmptyState('لا توجد نتائج مطابقة', icon: Icons.search_off),
        if (projects.isNotEmpty) ...[
          const SectionTitle('المشاريع'),
          for (final p in projects) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(p.name),
                subtitle: Text(p.description),
                trailing: StatusChip(p.status),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
        if (tasks.isNotEmpty) ...[
          const SectionTitle('المهام'),
          for (final t in tasks) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.assignment_outlined),
                title: Text(t.title),
                subtitle:
                    Text('${state.projectName(t.projectId)} • ${t.assignee}'),
                trailing: StatusChip(t.status),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
        if (meetings.isNotEmpty) ...[
          const SectionTitle('الاجتماعات'),
          for (final m in meetings) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(m.title),
                subtitle: Text('${m.dateText} • ${m.attendees}'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
        if (members.isNotEmpty) ...[
          const SectionTitle('الأعضاء'),
          for (final m in members) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(initials(m.name))),
                title: Text(m.name),
                subtitle: Text('${m.role} — ${m.department}'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}
