import 'package:flutter/material.dart';

import '../services/app_state.dart';
import 'dashboard_screen.dart';
import 'meetings_screen.dart';
import 'notifications_screen.dart';
import 'projects_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';
import 'team_screen.dart';

/// الهيكل الرئيسي: شريط علوي بتبديل مؤسسة، تنبيه دون إنترنت، تنقل سفلي.
class HomeShell extends StatefulWidget {
  final AppState state;
  const HomeShell({super.key, required this.state});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _titles = ['لوحة المؤشرات', 'المشاريع', 'المهام', 'البحث', 'المزيد'];

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pages = [
      DashboardScreen(state: state, goToTab: (t) => setState(() => _tab = t)),
      ProjectsScreen(state: state),
      TasksScreen(state: state),
      SearchScreen(state: state),
      _MoreScreen(state: state),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'تبديل المؤسسة',
            initialValue: state.orgId,
            onSelected: (id) => state.switchOrganization(id),
            itemBuilder: (_) => [
              for (final org in state.organizationsForUser(state.userName ?? ''))
                PopupMenuItem(
                  value: org.id,
                  child: Row(
                    children: [
                      Icon(
                        org.id == state.orgId
                            ? Icons.check_circle
                            : Icons.business_outlined,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(org.name),
                    ],
                  ),
                ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.business_outlined, size: 20),
                  const SizedBox(width: 4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Text(
                      state.organization.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (state.role != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      state.role!,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: state.darkMode ? 'الوضع الفاتح' : 'الوضع الداكن',
            icon: Icon(state.darkMode ? Icons.light_mode : Icons.dark_mode_outlined),
            onPressed: () => state.setDarkMode(!state.darkMode),
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.offline)
            MaterialBanner(
              leading: const Icon(Icons.cloud_off_outlined),
              content: Text(
                  'وضع دون إنترنت — التغييرات محفوظة محلياً (${state.pendingChanges} معلق للمزامنة)'),
              actions: [
                TextButton(
                  onPressed: () => state.setOffline(false),
                  child: const Text('إعادة الاتصال'),
                ),
              ],
            ),
          Expanded(child: IndexedStack(index: _tab, children: pages)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'اللوحة'),
          const NavigationDestination(
              icon: Icon(Icons.folder_outlined),
              selectedIcon: Icon(Icons.folder),
              label: 'المشاريع'),
          const NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'المهام'),
          const NavigationDestination(
              icon: Icon(Icons.search), label: 'البحث'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: state.unreadCount > 0,
              label: Text('${state.unreadCount}'),
              child: const Icon(Icons.more_horiz),
            ),
            label: 'المزيد',
          ),
        ],
      ),
    );
  }
}

class _MoreScreen extends StatelessWidget {
  final AppState state;
  const _MoreScreen({required this.state});

  void _open(BuildContext context, String title, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: ListenableBuilder(
            listenable: state,
            builder: (_, __) => page,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String, Widget)>[
      (Icons.event_outlined, 'الاجتماعات', 'محاضر وتلخيص ذكي', MeetingsScreen(state: state)),
      (Icons.group_outlined, 'الفرق والأعضاء', 'الأدوار ومصفوفة الصلاحيات RBAC', TeamScreen(state: state)),
      (
        Icons.notifications_outlined,
        'الإشعارات',
        state.unreadCount > 0 ? '${state.unreadCount} غير مقروء' : 'لا جديد',
        NotificationsScreen(state: state)
      ),
      (Icons.settings_outlined, 'الإعدادات', 'المظهر، دون إنترنت، المزامنة، عن المشروع', SettingsScreen(state: state)),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final item in items) ...[
          Card(
            child: ListTile(
              leading: Icon(item.$1),
              title: Text(item.$2,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(item.$3),
              trailing: const Icon(Icons.arrow_back_ios_new, size: 16),
              onTap: () => _open(context, item.$2, item.$4),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
