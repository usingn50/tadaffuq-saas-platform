import 'package:flutter_test/flutter_test.dart';
import 'package:tadaffuq/models/models.dart';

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
}
