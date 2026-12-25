import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  final AppState state;
  const LoginScreen({super.key, required this.state});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _accounts = [
    (
      name: 'عبدالله النجار',
      role: 'مدير',
      description: 'إدارة المؤسسات والمشاريع والإعدادات',
    ),
    (
      name: 'أحمد عبدالوهاب السفياني',
      role: 'مشرف',
      description: 'إدارة المشاريع والمهام والاجتماعات',
    ),
    (
      name: 'عاصم العتابي',
      role: 'عضو',
      description: 'تنفيذ المهام ومتابعة المشاريع',
    ),
  ];

  String? _selectedName;
  bool _loggingIn = false;

  AppState get state => widget.state;

  Future<void> _login(int orgId) async {
    final name = _selectedName;
    if (name == null) return;
    setState(() => _loggingIn = true);
    final success = await state.login(name, orgId);
    if (!mounted) return;
    setState(() => _loggingIn = false);
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد عضوية لهذا الحساب في المؤسسة المحددة')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selectedName;
    final organizations = selected == null
        ? const []
        : state.organizationsForUser(selected);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.gold, width: 1.4),
              ),
              child: const Icon(Icons.waves, color: AppTheme.gold, size: 34),
            ),
            const SizedBox(height: 18),
            Text(
              'تدفّق',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Container(width: 56, height: 3, color: AppTheme.gold),
            const SizedBox(height: 6),
            Text(
              'دخول آمن إلى مساحة مؤسستك لإدارة الفرق والمشاريع والعمليات',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            _StepHeader(
              number: '1',
              title: 'اختر حسابك التجريبي',
              active: selected == null,
            ),
            const SizedBox(height: 12),
            for (final account in _accounts) ...[
              Card(
                color: selected == account.name
                    ? scheme.primaryContainer
                    : null,
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(child: Text(initials(account.name))),
                  title: Text(
                    account.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${account.role} — ${account.description}'),
                  trailing: Icon(
                    selected == account.name
                        ? Icons.check_circle
                        : Icons.arrow_back_ios_new,
                    size: 18,
                    color: selected == account.name ? scheme.primary : null,
                  ),
                  onTap: () => setState(() => _selectedName = account.name),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (selected != null) ...[
              const SizedBox(height: 12),
              _StepHeader(
                number: '2',
                title: 'اختر المؤسسة وسياق الصلاحيات',
                active: true,
              ),
              const SizedBox(height: 6),
              Text(
                'لن تظهر إلا المؤسسات التي يملك الحساب عضوية فيها. الدور يحدد ما يمكنه فعله داخل المؤسسة المختارة.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final organization in organizations) ...[
                Builder(
                  builder: (context) {
                    final member = state.memberFor(selected, organization.id)!;
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: scheme.secondaryContainer,
                          child: Icon(Icons.business_outlined,
                              color: scheme.onSecondaryContainer),
                        ),
                        title: Text(
                          organization.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('${organization.sector} • دور: ${member.role}'),
                        trailing: _loggingIn
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.arrow_back_ios_new, size: 16),
                        onTap: _loggingIn ? null : () => _login(organization.id),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
            ],
            const SizedBox(height: 16),
            Text(
              'مشروع تخرج — كلية الهندسة وتقنية المعلومات\nجامعة الجند للعلوم والتكنولوجيا\nالحسابات والبيانات تجريبية ومحفوظة محلياً',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String number;
  final String title;
  final bool active;
  const _StepHeader({
    required this.number,
    required this.title,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor:
              active ? scheme.primary : scheme.surfaceContainerHighest,
          foregroundColor: active ? scheme.onPrimary : scheme.outline,
          child: Text(number, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
