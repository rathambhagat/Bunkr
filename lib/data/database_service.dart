import 'package:hive/hive.dart';
import 'models.dart';
import 'seeder.dart';

class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  late Box<Subject> _subjectsBox;
  late Box<TimetableSlot> _timetableBox;
  late Box<AttendanceLog> _logsBox;
  late Box<DailyOverride> _overridesBox;

  Future<void> initialize() async {
    _subjectsBox = await Hive.openBox<Subject>('subjects_box');
    _timetableBox = await Hive.openBox<TimetableSlot>('timetable_box');
    _logsBox = await Hive.openBox<AttendanceLog>('logs_box');
    _overridesBox = await Hive.openBox<DailyOverride>('overrides_box');

    // Seed timetable only on first launch
    if (_subjectsBox.isEmpty) {
      TimetableSeeder.seedAll(
        subjectsBox: _subjectsBox,
        timetableBox: _timetableBox,
      );
    }
  }

  // ============ SUBJECTS ============
  List<Subject> getAllSubjects() => _subjectsBox.values.toList();

  Subject? getSubject(String id) => _subjectsBox.get(id);

  Future<void> updateSubject(Subject subject) async {
    await _subjectsBox.put(subject.id, subject);
  }

  // ============ TIMETABLE ============
  List<TimetableSlot> getTodayClasses() {
    final today = _getCurrentDay();
    if (today == null) return [];

    return _timetableBox.values
        .where((slot) => slot.day == today)
        .toList()
      ..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
  }

  DayOfWeek? _getCurrentDay() {
    final weekday = DateTime.now().weekday;
    if (weekday >= 1 && weekday <= 5) {
      return DayOfWeek.values[weekday - 1];
    }
    return null; // Weekend
  }

  // ============ ATTENDANCE MARKING ============
  Future<void> markAttendance(String subjectId, AttendanceStatus status) async {
    // Cancel = class didn't happen, no math changes
    if (status == AttendanceStatus.cancel) return;

    final subject = _subjectsBox.get(subjectId);
    if (subject == null) return;

    subject.totalClasses += 1;

    if (status == AttendanceStatus.present) {
      subject.attendedClasses += 1;
    } else if (status == AttendanceStatus.bunk) {
      subject.bunkedClasses += 1;
    }
    // absent: total+1, attended stays same

    await _subjectsBox.put(subjectId, subject);

    // Log the attendance
    final log = AttendanceLog(
      id: '${DateTime.now().millisecondsSinceEpoch}_$subjectId',
      date: DateTime.now(),
      subjectId: subjectId,
      status: status,
    );
    await _logsBox.add(log);
  }

  // ============ STATS ============
  double getOverallPercentage() {
    final subjects = _subjectsBox.values.toList();
    int total = 0;
    int attended = 0;
    for (final s in subjects) {
      if (s.type == SubjectType.theory || s.type == SubjectType.lab) {
        total += s.totalClasses;
        attended += s.attendedClasses;
      }
    }
    return total == 0 ? 0.0 : (attended / total) * 100;
  }
}