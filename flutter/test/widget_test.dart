import 'package:flutter_test/flutter_test.dart';
import 'package:tadaffuq/models/models.dart';
import 'package:tadaffuq/services/app_state.dart';

void main() {
  test('بيانات الفريق والمؤسسات مكتملة', () {
    expect(kTeamNames.length, 7);
    expect(kOrganizations.length, 3);
    expect(kTaskStatuses, contains('مكتملة'));
  });

  test('تحويل المهمة من وإلى Map', () {
    const task = TaskItem(
      orgId: 1,
      projectId: 1,
      title: 'مهمة اختبار',
      description: 'وصف',
      status: 'جديدة',
      priority: 'عالية',
      assignee: 'عبدالله النجار',
      dueDate: '2027-01-01',
    );
    final restored = TaskItem.fromMap(task.toMap());
    expect(restored.title, task.title);
    expect(restored.priority, 'عالية');
  });

  test('المؤسسات والصلاحيات تتبع عضوية الحساب', () {
    final state = AppState()
      ..userName = 'عاصم العتابي'
      ..role = 'عضو'
      ..orgId = 1;

    expect(state.organizationsForUser('عاصم العتابي').map((o) => o.id), [1, 2]);
    expect(state.currentMember?.role, 'عضو');
    expect(state.can(Permission.manageTasks), isTrue);
    expect(state.can(Permission.manageProjects), isFalse);
    expect(state.can(Permission.deleteTasks), isFalse);
  });
}
