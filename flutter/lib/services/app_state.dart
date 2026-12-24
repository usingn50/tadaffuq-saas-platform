import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'database_service.dart';
import 'settings_service.dart';

/// حالة التطبيق المركزية: جلسة، مؤسسة حالية، بيانات المؤسسة، وضع دون إنترنت.
class AppState extends ChangeNotifier {
  final DatabaseService database = DatabaseService();
  final SettingsService settings = SettingsService();

  bool loading = true;
  String? userName;
  String? role;
  int orgId = 1;
  bool darkMode = false;
  bool offline = false;
  int pendingChanges = 0;
  bool syncing = false;

  List<Project> projects = [];
  List<TaskItem> tasks = [];
  List<Meeting> meetings = [];
  List<AppNotification> notifications = [];

  Organization get organization =>
      kOrganizations.firstWhere((o) => o.id == orgId);

  List<Member> get members =>
      kMembers.where((m) => m.orgId == orgId).toList();

  bool get isManager => role == 'مدير';
  bool get canManageProjects => role == 'مدير' || role == 'مشرف';
  int get unreadCount => notifications.where((n) => !n.isRead).length;

  int get completedTasks => tasks.where((t) => t.status == 'مكتملة').length;
  double get completionRatio =>
      tasks.isEmpty ? 0 : completedTasks / tasks.length;

  /// درجة صحة المؤسسة محسوبة من الإنجاز والمهام الحرجة المفتوحة.
  int get healthScore {
    if (tasks.isEmpty) return 100;
    final criticalOpen = tasks
        .where((t) => t.priority == 'حرجة' && t.status != 'مكتملة')
        .length;
    final score = 55 + completionRatio * 45 - criticalOpen * 4;
    return score.clamp(0, 100).round();
  }

  double projectProgress(int projectId) {
    final list = tasks.where((t) => t.projectId == projectId).toList();
    if (list.isEmpty) return 0;
    return list.where((t) => t.status == 'مكتملة').length / list.length;
  }

  String projectName(int projectId) {
    for (final p in projects) {
      if (p.id == projectId) return p.name;
    }
    return 'مشروع';
  }

  Future<void> init() async {
    userName = await settings.userName();
    role = await settings.role();
    orgId = await settings.orgId();
    darkMode = await settings.darkMode();
    offline = await settings.offlineMode();
    pendingChanges = await settings.pendingChanges();
    await database.seedIfEmpty();
    await reload();
    loading = false;
    notifyListeners();
  }

  Future<void> reload() async {
    projects = await database.projects(orgId);
    tasks = await database.tasks(orgId);
    meetings = await database.meetings(orgId);
    notifications = await database.notifications(orgId);
    notifyListeners();
  }

  Future<void> _afterWrite() async {
    if (offline) {
      pendingChanges++;
      await settings.savePendingChanges(pendingChanges);
    }
    await reload();
  }

  Future<void> login(String name, String userRole) async {
    userName = name;
    role = userRole;
    await settings.saveSession(name, userRole);
    notifyListeners();
  }

  Future<void> logout() async {
    userName = null;
    role = null;
    await settings.clearSession();
    notifyListeners();
  }

  Future<void> switchOrganization(int id) async {
    orgId = id;
    await settings.saveOrgId(id);
    await reload();
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await settings.saveDarkMode(value);
    notifyListeners();
  }

  Future<void> setOffline(bool value) async {
    offline = value;
    await settings.saveOfflineMode(value);
    notifyListeners();
  }

  /// مزامنة محاكاة موضحة: ترسل التغييرات المعلقة عند عودة الاتصال.
  Future<int> syncNow() async {
    if (offline || pendingChanges == 0) return 0;
    syncing = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final sent = pendingChanges;
    pendingChanges = 0;
    await settings.savePendingChanges(0);
    await database.insertNotification(AppNotification(
      orgId: orgId,
      title: 'اكتملت المزامنة',
      body: 'تمت مزامنة $sent تغييراً كان معلقاً أثناء وضع دون إنترنت',
      isRead: false,
      timeText: 'الآن',
    ));
    syncing = false;
    await reload();
    return sent;
  }

  // ---- عمليات المشاريع والمهام والاجتماعات ----
  Future<void> addProject(Project p) async {
    await database.insertProject(p);
    await _afterWrite();
  }

  Future<void> updateProject(Project p) async {
    await database.updateProject(p);
    await _afterWrite();
  }

  Future<void> deleteProject(int id) async {
    await database.deleteProject(id);
    await _afterWrite();
  }

  Future<void> addTask(TaskItem t) async {
    await database.insertTask(t);
    await _afterWrite();
  }

  Future<void> updateTask(TaskItem t) async {
    await database.updateTask(t);
    await _afterWrite();
  }

  Future<void> moveTask(TaskItem t, String newStatus) async {
    await database.updateTask(t.copyWith(status: newStatus));
    await _afterWrite();
  }

  Future<void> deleteTask(int id) async {
    await database.deleteTask(id);
    await _afterWrite();
  }

  Future<void> addMeeting(Meeting m) async {
    await database.insertMeeting(m);
    await _afterWrite();
  }

  /// تلخيص محلي تجريبي لمحضر الاجتماع (يحاكي تلخيص الذكاء الاصطناعي في المنصة).
  Future<void> summarizeMeeting(Meeting m) async {
    final sentences = m.notes
        .split('.')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final points = sentences.map((s) => '• $s').join('\n');
    final summary = 'ملخص الاجتماع (تلخيص محلي تجريبي):\n$points\n'
        'الحضور: ${m.attendees}';
    await database.updateMeeting(Meeting(
      id: m.id,
      orgId: m.orgId,
      title: m.title,
      dateText: m.dateText,
      attendees: m.attendees,
      notes: m.notes,
      summary: summary,
    ));
    await _afterWrite();
  }

  Future<void> markNotificationRead(int id) async {
    await database.markNotificationRead(id);
    await reload();
  }

  Future<void> markAllNotificationsRead() async {
    await database.markAllNotificationsRead(orgId);
    await reload();
  }

  Future<void> resetDemoData() async {
    await database.resetDemoData();
    pendingChanges = 0;
    await settings.savePendingChanges(0);
    await reload();
  }
}
