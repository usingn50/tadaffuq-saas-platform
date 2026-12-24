import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(initials(state.userName ?? '؟'))),
            title: Text(state.userName ?? '',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${state.role} — ${state.organization.name}'),
          ),
        ),
        const SectionTitle('المظهر والاتصال'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('الوضع الداكن'),
                value: state.darkMode,
                onChanged: state.setDarkMode,
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.cloud_off_outlined),
                title: const Text('وضع دون إنترنت'),
                subtitle: const Text(
                    'التغييرات تُحفظ محلياً وتُعلَّم للمزامنة عند عودة الاتصال'),
                value: state.offline,
                onChanged: state.setOffline,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.sync),
                title: const Text('المزامنة'),
                subtitle: Text(state.offline
                    ? 'غير متاح أثناء وضع دون إنترنت — ${state.pendingChanges} تغيير معلق'
                    : '${state.pendingChanges} تغيير بانتظار المزامنة'),
                trailing: FilledButton.tonal(
                  onPressed: (state.offline ||
                          state.pendingChanges == 0 ||
                          state.syncing)
                      ? null
                      : () async {
                          final sent = await state.syncNow();
                          if (context.mounted && sent > 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('تمت مزامنة $sent تغييراً بنجاح')),
                            );
                          }
                        },
                  child: Text(state.syncing ? 'جارٍ…' : 'زامن الآن'),
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('المؤسسة الحالية'),
        Card(
          child: Column(
            children: [
              for (final org in kOrganizations)
                RadioListTile<int>(
                  value: org.id,
                  groupValue: state.orgId,
                  title: Text(org.name),
                  subtitle: Text(org.sector),
                  onChanged: (v) {
                    if (v != null) state.switchOrganization(v);
                  },
                ),
            ],
          ),
        ),
        const SectionTitle('عن المشروع'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تدفّق — منصة SaaS سحابية ذكية متعددة المؤسسات لإدارة الفرق والمشاريع والعمليات بالذكاء الاصطناعي',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                    'مشروع تخرج — كلية الهندسة وتقنية المعلومات، قسم تقنية المعلومات، جامعة الجند للعلوم والتكنولوجيا.'),
                const SizedBox(height: 12),
                const Text('فريق المشروع:',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                for (var i = 0; i < kTeamNames.length; i++)
                  Text('${i + 1}. ${kTeamNames[i]}'),
                const SizedBox(height: 12),
                const Text(
                    'البيانات في هذا التطبيق تجريبية ومحفوظة محلياً في قاعدة SQLite على الجهاز، والمزامنة محاكاة موضحة داخل التطبيق.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () async {
            await state.resetDemoData();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('أُعيد تعيين البيانات التجريبية')),
              );
            }
          },
          icon: const Icon(Icons.restart_alt),
          label: const Text('إعادة تعيين البيانات التجريبية'),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: state.logout,
          icon: const Icon(Icons.logout),
          label: const Text('تسجيل الخروج'),
        ),
      ],
    );
  }
}
