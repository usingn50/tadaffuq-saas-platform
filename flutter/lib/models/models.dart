// نماذج البيانات الأساسية في منصة «تدفّق».

class Organization {
  final int id;
  final String name;
  final String sector;
  const Organization(this.id, this.name, this.sector);
}

const List<Organization> kOrganizations = [
  Organization(1, 'شركة الأفق للتقنية', 'تقنية معلومات'),
  Organization(2, 'منظمة بناء للتنمية', 'منظمة غير ربحية'),
  Organization(3, 'مكتب اليمامة للاستشارات', 'استشارات إدارية'),
];

class Member {
  final String name;
  final String role; // مدير / مشرف / عضو
  final String department;
  final int orgId;
  const Member(this.name, this.role, this.department, this.orgId);
}

/// أعضاء تجريبيون — أسماء فريق مشروع التخرج.
const List<Member> kMembers = [
  Member('عبدالله النجار', 'مدير', 'إدارة المنصة', 1),
  Member('أحمد عبدالوهاب السفياني', 'مشرف', 'تطوير البرمجيات', 1),
  Member('سليمان المغلس', 'مشرف', 'العمليات', 1),
  Member('بشار محمد', 'عضو', 'تطوير البرمجيات', 1),
  Member('محمد عدنان', 'عضو', 'ضمان الجودة', 1),
  Member('عبدالله محمد', 'عضو', 'الدعم الفني', 1),
  Member('عاصم العتابي', 'عضو', 'تطوير البرمجيات', 1),
  Member('عبدالله النجار', 'مدير', 'إدارة البرامج', 2),
  Member('سليمان المغلس', 'مشرف', 'المشاريع الميدانية', 2),
  Member('بشار محمد', 'عضو', 'المتابعة والتقييم', 2),
  Member('عاصم العتابي', 'عضو', 'اللوجستيات', 2),
  Member('أحمد عبدالوهاب السفياني', 'مدير', 'الاستشارات', 3),
  Member('محمد عدنان', 'مشرف', 'دراسات السوق', 3),
  Member('عبدالله محمد', 'عضو', 'التقارير', 3),
];

const List<String> kTeamNames = [
  'أحمد عبدالوهاب السفياني',
  'سليمان المغلس',
  'عبدالله النجار',
  'بشار محمد',
  'محمد عدنان',
  'عبدالله محمد',
  'عاصم العتابي',
];

const List<String> kTaskStatuses = ['جديدة', 'قيد التنفيذ', 'قيد المراجعة', 'مكتملة'];
const List<String> kPriorities = ['منخفضة', 'متوسطة', 'عالية', 'حرجة'];
const List<String> kRoles = ['مدير', 'مشرف', 'عضو'];

enum Permission {
  manageProjects,
  deleteProjects,
  manageTasks,
  deleteTasks,
  manageMeetings,
  viewTeam,
  manageSettings,
  switchOrganizations,
}

class Project {
  final int? id;
  final int orgId;
  final String name;
  final String description;
  final String status;
  final String dueDate;
  const Project({
    this.id,
    required this.orgId,
    required this.name,
    required this.description,
    required this.status,
    required this.dueDate,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'org_id': orgId,
        'name': name,
        'description': description,
        'status': status,
        'due_date': dueDate,
      };

  factory Project.fromMap(Map<String, Object?> m) => Project(
        id: m['id'] as int?,
        orgId: m['org_id'] as int,
        name: m['name'] as String,
        description: m['description'] as String,
        status: m['status'] as String,
        dueDate: m['due_date'] as String,
      );
}

class TaskItem {
  final int? id;
  final int orgId;
  final int projectId;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String assignee;
  final String dueDate;
  const TaskItem({
    this.id,
    required this.orgId,
    required this.projectId,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.assignee,
    required this.dueDate,
  });

  TaskItem copyWith({String? status}) => TaskItem(
        id: id,
        orgId: orgId,
        projectId: projectId,
        title: title,
        description: description,
        status: status ?? this.status,
        priority: priority,
        assignee: assignee,
        dueDate: dueDate,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'org_id': orgId,
        'project_id': projectId,
        'title': title,
        'description': description,
        'status': status,
        'priority': priority,
        'assignee': assignee,
        'due_date': dueDate,
      };

  factory TaskItem.fromMap(Map<String, Object?> m) => TaskItem(
        id: m['id'] as int?,
        orgId: m['org_id'] as int,
        projectId: m['project_id'] as int,
        title: m['title'] as String,
        description: m['description'] as String,
        status: m['status'] as String,
        priority: m['priority'] as String,
        assignee: m['assignee'] as String,
        dueDate: m['due_date'] as String,
      );
}

class Meeting {
  final int? id;
  final int orgId;
  final String title;
  final String dateText;
  final String attendees;
  final String notes;
  final String summary;
  const Meeting({
    this.id,
    required this.orgId,
    required this.title,
    required this.dateText,
    required this.attendees,
    required this.notes,
    required this.summary,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'org_id': orgId,
        'title': title,
        'date_text': dateText,
        'attendees': attendees,
        'notes': notes,
        'summary': summary,
      };

  factory Meeting.fromMap(Map<String, Object?> m) => Meeting(
        id: m['id'] as int?,
        orgId: m['org_id'] as int,
        title: m['title'] as String,
        dateText: m['date_text'] as String,
        attendees: m['attendees'] as String,
        notes: m['notes'] as String,
        summary: m['summary'] as String,
      );
}

class AppNotification {
  final int? id;
  final int orgId;
  final String title;
  final String body;
  final bool isRead;
  final String timeText;
  const AppNotification({
    this.id,
    required this.orgId,
    required this.title,
    required this.body,
    required this.isRead,
    required this.timeText,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'org_id': orgId,
        'title': title,
        'body': body,
        'is_read': isRead ? 1 : 0,
        'time_text': timeText,
      };

  factory AppNotification.fromMap(Map<String, Object?> m) => AppNotification(
        id: m['id'] as int?,
        orgId: m['org_id'] as int,
        title: m['title'] as String,
        body: m['body'] as String,
        isRead: (m['is_read'] as int) == 1,
        timeText: m['time_text'] as String,
      );
}
