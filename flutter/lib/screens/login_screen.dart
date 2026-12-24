import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// تسجيل دخول تجريبي بثلاثة أدوار بأسماء فريق المشروع.
class LoginScreen extends StatelessWidget {
  final AppState state;
  const LoginScreen({super.key, required this.state});

  static const _accounts = [
    ('عبدالله النجار', 'مدير', 'صلاحيات كاملة: مؤسسات، مشاريع، فرق، إعدادات'),
    ('أحمد عبدالوهاب السفياني', 'مشرف', 'إدارة المشاريع والمهام والاجتماعات'),
    ('عاصم العتابي', 'عضو', 'تنفيذ المهام ومتابعة المشاريع'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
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
            Text('تدفّق',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    )),
            const SizedBox(height: 8),
            Container(width: 56, height: 3, color: AppTheme.gold),
            const SizedBox(height: 6),
            Text(
              'منصة SaaS ذكية متعددة المؤسسات لإدارة الفرق والمشاريع والعمليات',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            Text('اختر حساباً تجريبياً للدخول',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final account in _accounts) ...[
              Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(child: Text(initials(account.$1))),
                  title: Text(account.$1,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${account.$2} — ${account.$3}'),
                  trailing: const Icon(Icons.arrow_back_ios_new, size: 16),
                  onTap: () => state.login(account.$1, account.$2),
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 16),
            Text(
              'مشروع تخرج — كلية الهندسة وتقنية المعلومات\nجامعة الجند للعلوم والتكنولوجيا\nالبيانات تجريبية ومحفوظة محلياً على الجهاز',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
