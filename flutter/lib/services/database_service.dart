import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

/// قاعدة بيانات SQLite محلية حقيقية على الجهاز (sqflite).
/// كل البيانات معزولة بالمؤسسة عبر عمود org_id.
class DatabaseService {
  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'tadaffuq.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            org_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            status TEXT NOT NULL,
            due_date TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            org_id INTEGER NOT NULL,
            project_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            status TEXT NOT NULL,
            priority TEXT NOT NULL,
            assignee TEXT NOT NULL,
            due_date TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE meetings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            org_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            date_text TEXT NOT NULL,
            attendees TEXT NOT NULL,
            notes TEXT NOT NULL,
            summary TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE notifications(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            org_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            is_read INTEGER NOT NULL DEFAULT 0,
            time_text TEXT NOT NULL
          )''');
        await _createIndexes(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createIndexes(db);
      },
    );
    return _db!;
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('CREATE INDEX IF NOT EXISTS idx_projects_org ON projects(org_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_tasks_org ON tasks(org_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_tasks_org_project ON tasks(org_id, project_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_meetings_org ON meetings(org_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_notifications_org ON notifications(org_id)');
  }

  Future<bool> isEmpty() async {
    final d = await db;
    final rows = await d.rawQuery('SELECT COUNT(*) AS c FROM projects');
    return (rows.first['c'] as int) == 0;
  }

  Future<void> seedIfEmpty() async {
    if (!await isEmpty()) return;
    final d = await db;
    final batch = d.batch();

    final projects = <Project>[
      const Project(orgId: 1, name: 'بوابة الدفع الإلكتروني', description: 'ربط بوابات دفع محلية ودولية بواجهة موحدة', status: 'قيد التنفيذ', dueDate: '2027-02-15'),
      const Project(orgId: 1, name: 'تطبيق العميل للجوال', description: 'تطبيق متابعة الطلبات والفواتير للعملاء', status: 'قيد التنفيذ', dueDate: '2027-03-01'),
      const Project(orgId: 1, name: 'ترقية البنية السحابية', description: 'نقل الخدمات إلى حاويات مع مراقبة مركزية', status: 'جديدة', dueDate: '2027-04-10'),
      const Project(orgId: 2, name: 'مشروع المياه الريفية', description: 'حفر آبار وشبكات توزيع لقرى مستهدفة', status: 'قيد التنفيذ', dueDate: '2027-05-20'),
      const Project(orgId: 2, name: 'برنامج التمكين المهني', description: 'تدريب مهني للشباب مع منح أدوات', status: 'قيد التنفيذ', dueDate: '2027-03-30'),
      const Project(orgId: 3, name: 'دراسة سوق التجزئة', description: 'تحليل سوق التجزئة في ثلاث محافظات', status: 'قيد المراجعة', dueDate: '2027-01-25'),
      const Project(orgId: 3, name: 'خطة التحول الرقمي', description: 'خارطة طريق تحول رقمي لعميل صناعي', status: 'جديدة', dueDate: '2027-06-15'),
    ];
    for (final pr in projects) {
      batch.insert('projects', pr.toMap());
    }
    await batch.commit(noResult: true);

    // المشاريع أخذت معرّفات 1..7 بالترتيب أعلاه
    final tasks = <TaskItem>[
      const TaskItem(orgId: 1, projectId: 1, title: 'تصميم واجهة الدفع', description: 'شاشات دفع عربية RTL بخطوات قصيرة', status: 'مكتملة', priority: 'عالية', assignee: 'بشار محمد', dueDate: '2026-12-28'),
      const TaskItem(orgId: 1, projectId: 1, title: 'ربط بوابة القطيبي', description: 'تكامل API وتأكيد العمليات', status: 'قيد التنفيذ', priority: 'حرجة', assignee: 'عاصم العتابي', dueDate: '2027-01-10'),
      const TaskItem(orgId: 1, projectId: 1, title: 'اختبارات الأمان', description: 'فحص ثغرات وتشفير بيانات البطاقات', status: 'جديدة', priority: 'عالية', assignee: 'محمد عدنان', dueDate: '2027-01-20'),
      const TaskItem(orgId: 1, projectId: 2, title: 'شاشة تتبع الطلب', description: 'خريطة وحالة لحظية للطلب', status: 'قيد المراجعة', priority: 'متوسطة', assignee: 'بشار محمد', dueDate: '2027-01-05'),
      const TaskItem(orgId: 1, projectId: 2, title: 'إشعارات فورية', description: 'تنبيهات حالة الطلب والعروض', status: 'قيد التنفيذ', priority: 'متوسطة', assignee: 'عبدالله محمد', dueDate: '2027-01-18'),
      const TaskItem(orgId: 1, projectId: 3, title: 'جرد الخدمات الحالية', description: 'توثيق الخدمات والاعتماديات', status: 'جديدة', priority: 'منخفضة', assignee: 'أحمد عبدالوهاب السفياني', dueDate: '2027-02-01'),
      const TaskItem(orgId: 2, projectId: 4, title: 'مسح القرى المستهدفة', description: 'بيانات سكان ومصادر مياه حالية', status: 'مكتملة', priority: 'عالية', assignee: 'بشار محمد', dueDate: '2026-12-20'),
      const TaskItem(orgId: 2, projectId: 4, title: 'حفر البئر الأول', description: 'تعاقد مقاول وبدء الحفر', status: 'قيد التنفيذ', priority: 'حرجة', assignee: 'عاصم العتابي', dueDate: '2027-02-10'),
      const TaskItem(orgId: 2, projectId: 5, title: 'اختيار المتدربين', description: 'مقابلات ومعايير قبول', status: 'قيد التنفيذ', priority: 'متوسطة', assignee: 'سليمان المغلس', dueDate: '2027-01-15'),
      const TaskItem(orgId: 3, projectId: 6, title: 'تحليل الاستبيانات', description: 'تنظيف البيانات واستخراج المؤشرات', status: 'قيد المراجعة', priority: 'عالية', assignee: 'محمد عدنان', dueDate: '2027-01-08'),
      const TaskItem(orgId: 3, projectId: 7, title: 'ورشة أصحاب المصلحة', description: 'جمع متطلبات الإدارات', status: 'جديدة', priority: 'متوسطة', assignee: 'أحمد عبدالوهاب السفياني', dueDate: '2027-02-20'),
    ];
    final b2 = d.batch();
    for (final t in tasks) {
      b2.insert('tasks', t.toMap());
    }
    final meetings = <Meeting>[
      const Meeting(orgId: 1, title: 'مراجعة تقدم بوابة الدفع', dateText: 'الأحد 10:00 صباحاً', attendees: 'عبدالله النجار، عاصم العتابي، بشار محمد', notes: 'تم إنجاز تصميم الواجهة. ربط القطيبي يحتاج مفاتيح إنتاج. اختبارات الأمان تبدأ الأسبوع القادم.', summary: ''),
      const Meeting(orgId: 1, title: 'تخطيط الربع الأول', dateText: 'الثلاثاء 12:00 ظهراً', attendees: 'كل الفريق', notes: 'أولويات الربع: إطلاق بوابة الدفع، نسخة تجريبية لتطبيق العميل، بدء ترقية البنية السحابية.', summary: ''),
      const Meeting(orgId: 2, title: 'تنسيق مشروع المياه', dateText: 'الاثنين 9:00 صباحاً', attendees: 'سليمان المغلس، عاصم العتابي', notes: 'اكتمل المسح. المقاول جاهز. نحتاج تصاريح الحفر من السلطة المحلية.', summary: ''),
      const Meeting(orgId: 3, title: 'عرض نتائج دراسة السوق', dateText: 'الأربعاء 11:00 صباحاً', attendees: 'أحمد عبدالوهاب السفياني، محمد عدنان', notes: 'المؤشرات الأولية جاهزة. العميل طلب تفصيلاً حسب المحافظة.', summary: ''),
    ];
    for (final m in meetings) {
      b2.insert('meetings', m.toMap());
    }
    final notes = <AppNotification>[
      const AppNotification(orgId: 1, title: 'مهمة حرجة قيد التنفيذ', body: 'ربط بوابة القطيبي بيد عاصم العتابي، الاستحقاق 2027-01-10', isRead: false, timeText: 'قبل ساعة'),
      const AppNotification(orgId: 1, title: 'اجتماع قادم', body: 'مراجعة تقدم بوابة الدفع يوم الأحد 10:00 صباحاً', isRead: false, timeText: 'قبل 3 ساعات'),
      const AppNotification(orgId: 1, title: 'اكتملت مهمة', body: 'تصميم واجهة الدفع اكتملت بيد بشار محمد', isRead: true, timeText: 'أمس'),
      const AppNotification(orgId: 2, title: 'اكتمل مسح القرى', body: 'بيانات القرى المستهدفة جاهزة لبدء الحفر', isRead: false, timeText: 'قبل يومين'),
      const AppNotification(orgId: 3, title: 'مراجعة دراسة السوق', body: 'تحليل الاستبيانات في مرحلة المراجعة', isRead: false, timeText: 'قبل 5 ساعات'),
    ];
    for (final n in notes) {
      b2.insert('notifications', n.toMap());
    }
    await b2.commit(noResult: true);
  }

  Future<void> resetDemoData() async {
    final d = await db;
    await d.delete('tasks');
    await d.delete('projects');
    await d.delete('meetings');
    await d.delete('notifications');
    await d.execute("DELETE FROM sqlite_sequence WHERE name IN ('projects','tasks','meetings','notifications')");
    await seedIfEmpty();
  }

  // ---- مشاريع ----
  Future<List<Project>> projects(int orgId) async {
    final d = await db;
    final rows = await d.query('projects', where: 'org_id = ?', whereArgs: [orgId], orderBy: 'id');
    return rows.map(Project.fromMap).toList();
  }

  Future<void> insertProject(Project p) async =>
      (await db).insert('projects', p.toMap());

  Future<void> updateProject(Project p) async =>
      (await db).update('projects', p.toMap(),
          where: 'id = ? AND org_id = ?', whereArgs: [p.id, p.orgId]);

  Future<void> deleteProject(int id, int orgId) async {
    final d = await db;
    await d.delete('tasks',
        where: 'project_id = ? AND org_id = ?', whereArgs: [id, orgId]);
    await d.delete('projects',
        where: 'id = ? AND org_id = ?', whereArgs: [id, orgId]);
  }

  // ---- مهام ----
  Future<List<TaskItem>> tasks(int orgId) async {
    final d = await db;
    final rows = await d.query('tasks', where: 'org_id = ?', whereArgs: [orgId], orderBy: 'id');
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<void> insertTask(TaskItem t) async => (await db).insert('tasks', t.toMap());

  Future<void> updateTask(TaskItem t) async =>
      (await db).update('tasks', t.toMap(),
          where: 'id = ? AND org_id = ?', whereArgs: [t.id, t.orgId]);

  Future<void> deleteTask(int id, int orgId) async =>
      (await db).delete('tasks',
          where: 'id = ? AND org_id = ?', whereArgs: [id, orgId]);

  // ---- اجتماعات ----
  Future<List<Meeting>> meetings(int orgId) async {
    final d = await db;
    final rows = await d.query('meetings', where: 'org_id = ?', whereArgs: [orgId], orderBy: 'id');
    return rows.map(Meeting.fromMap).toList();
  }

  Future<void> insertMeeting(Meeting m) async =>
      (await db).insert('meetings', m.toMap());

  Future<void> updateMeeting(Meeting m) async =>
      (await db).update('meetings', m.toMap(),
          where: 'id = ? AND org_id = ?', whereArgs: [m.id, m.orgId]);

  // ---- إشعارات ----
  Future<List<AppNotification>> notifications(int orgId) async {
    final d = await db;
    final rows = await d.query('notifications', where: 'org_id = ?', whereArgs: [orgId], orderBy: 'id DESC');
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<void> insertNotification(AppNotification n) async =>
      (await db).insert('notifications', n.toMap());

  Future<void> markNotificationRead(int id, int orgId) async => (await db).update(
        'notifications',
        {'is_read': 1},
        where: 'id = ? AND org_id = ?',
        whereArgs: [id, orgId],
      );

  Future<void> markAllNotificationsRead(int orgId) async => (await db).update(
        'notifications',
        {'is_read': 1},
        where: 'org_id = ?',
        whereArgs: [orgId],
      );
}
