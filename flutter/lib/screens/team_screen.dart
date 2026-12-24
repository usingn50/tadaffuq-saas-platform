import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../widgets/common.dart';

class TeamScreen extends StatelessWidget {
  final AppState state;
  const TeamScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final members = state.members;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('فريق ${state.organization.name}',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        for (final member in members) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(initials(member.name))),
              title: Text(member.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(member.department),
              trailing: StatusChip(member.role),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SectionTitle('مصفوفة الصلاحيات RBAC'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('الإجراء')),
                  DataColumn(label: Text('مدير')),
                  DataColumn(label: Text('مشرف')),
                  DataColumn(label: Text('عضو')),
                ],
                rows: const [
                  DataRow(cells: [
                    DataCell(Text('إنشاء وحذف المشاريع')),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.remove)),
                    DataCell(Icon(Icons.close, color: Colors.red)),
                  ]),
                  DataRow(cells: [
                    DataCell(Text('تعديل المشاريع')),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.close, color: Colors.red)),
                  ]),
                  DataRow(cells: [
                    DataCell(Text('إنشاء ونقل المهام')),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                  ]),
                  DataRow(cells: [
                    DataCell(Text('حذف المهام')),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.close, color: Colors.red)),
                  ]),
                  DataRow(cells: [
                    DataCell(Text('تبديل المؤسسات')),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                    DataCell(Icon(Icons.check, color: Colors.green)),
                  ]),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'دورك الحالي: ${state.role}. جرّب تسجيل الخروج والدخول بدور آخر لترى اختلاف الصلاحيات في الواجهة.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
