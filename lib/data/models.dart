import 'package:hive/hive.dart';

enum AttendanceStatus { present, absent, bunk, cancel }
enum SubjectType { theory, lab, project, library, sports }
enum DayOfWeek { monday, tuesday, wednesday, thursday, friday }

class Subject {
  final String id;
  final String name;
  final SubjectType type;
  int totalClasses;
  int attendedClasses;
  int bunkedClasses;

  Subject({
    required this.id,
    required this.name,
    required this.type,
    this.totalClasses = 0,
    this.attendedClasses = 0,
    this.bunkedClasses = 0,
  });

  double get percentage => totalClasses == 0 ? 0.0 : (attendedClasses / totalClasses) * 100;

  int classesNeededFor75() {
    final needed = (3 * totalClasses) - (4 * attendedClasses);
    return needed > 0 ? needed : 0;
  }

  int canBunkFor75() {
    final canBunk = ((4 * attendedClasses) - (3 * totalClasses)) ~/ 3;
    return canBunk > 0 ? canBunk : 0;
  }
}

class SubjectAdapter extends TypeAdapter<Subject> {
  @override
  final int typeId = 0;

  @override
  Subject read(BinaryReader reader) {
    return Subject(
      id: reader.read() as String,
      name: reader.read() as String,
      type: SubjectType.values[reader.read() as int],
      totalClasses: reader.read() as int,
      attendedClasses: reader.read() as int,
      bunkedClasses: reader.read() as int,
    );
  }

  @override
  void write(BinaryWriter writer, Subject obj) {
    writer
      ..write(obj.id)
      ..write(obj.name)
      ..write(obj.type.index)
      ..write(obj.totalClasses)
      ..write(obj.attendedClasses)
      ..write(obj.bunkedClasses);
  }
}

class TimetableSlot {
  final String id;
  final DayOfWeek day;
  final int periodNumber;
  final String? subjectId;
  final String roomNo;
  final bool isRecess;

  TimetableSlot({
    required this.id,
    required this.day,
    required this.periodNumber,
    this.subjectId,
    this.roomNo = '',
    this.isRecess = false,
  });
}

class TimetableSlotAdapter extends TypeAdapter<TimetableSlot> {
  @override
  final int typeId = 1;

  @override
  TimetableSlot read(BinaryReader reader) {
    return TimetableSlot(
      id: reader.read() as String,
      day: DayOfWeek.values[reader.read() as int],
      periodNumber: reader.read() as int,
      subjectId: reader.read() as String?,
      roomNo: reader.read() as String,
      isRecess: reader.read() as bool,
    );
  }

  @override
  void write(BinaryWriter writer, TimetableSlot obj) {
    writer
      ..write(obj.id)
      ..write(obj.day.index)
      ..write(obj.periodNumber)
      ..write(obj.subjectId)
      ..write(obj.roomNo)
      ..write(obj.isRecess);
  }
}

class AttendanceLog {
  final String id;
  final DateTime date;
  final String subjectId;
  final AttendanceStatus status;

  AttendanceLog({
    required this.id,
    required this.date,
    required this.subjectId,
    required this.status,
  });
}

class AttendanceLogAdapter extends TypeAdapter<AttendanceLog> {
  @override
  final int typeId = 2;

  @override
  AttendanceLog read(BinaryReader reader) {
    return AttendanceLog(
      id: reader.read() as String,
      date: reader.read() as DateTime,
      subjectId: reader.read() as String,
      status: AttendanceStatus.values[reader.read() as int],
    );
  }

  @override
  void write(BinaryWriter writer, AttendanceLog obj) {
    writer
      ..write(obj.id)
      ..write(obj.date)
      ..write(obj.subjectId)
      ..write(obj.status.index);
  }
}

class DailyOverride {
  final String id;
  final DateTime date;
  final int periodNumber;
  final String originalSubjectId;
  final String newSubjectId;

  DailyOverride({
    required this.id,
    required this.date,
    required this.periodNumber,
    required this.originalSubjectId,
    required this.newSubjectId,
  });
}

class DailyOverrideAdapter extends TypeAdapter<DailyOverride> {
  @override
  final int typeId = 3;

  @override
  DailyOverride read(BinaryReader reader) {
    return DailyOverride(
      id: reader.read() as String,
      date: reader.read() as DateTime,
      periodNumber: reader.read() as int,
      originalSubjectId: reader.read() as String,
      newSubjectId: reader.read() as String,
    );
  }

  @override
  void write(BinaryWriter writer, DailyOverride obj) {
    writer
      ..write(obj.id)
      ..write(obj.date)
      ..write(obj.periodNumber)
      ..write(obj.originalSubjectId)
      ..write(obj.newSubjectId);
  }
}