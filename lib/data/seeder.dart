import 'package:hive/hive.dart';
import 'models.dart';

class TimetableSeeder {
  static void seedAll({
    required Box<Subject> subjectsBox,
    required Box<TimetableSlot> timetableBox,
  }) {
    // ============ SUBJECTS (Theory & Labs strictly separated) ============
    final subjects = [
      Subject(id: 'sub_mdm', name: 'MDM', type: SubjectType.theory),
      Subject(id: 'sub_pe2', name: 'PE-2', type: SubjectType.theory),
      Subject(id: 'sub_pe2_lab', name: 'Lab: PE-2', type: SubjectType.lab),
      Subject(id: 'sub_pe3', name: 'PE-3', type: SubjectType.theory),
      Subject(id: 'sub_pe3_lab', name: 'Lab: PE-3', type: SubjectType.lab),
      Subject(id: 'sub_nlp', name: 'NLP', type: SubjectType.theory),
      Subject(id: 'sub_cv', name: 'CV', type: SubjectType.theory),
      Subject(id: 'sub_dtrm', name: 'DTRM', type: SubjectType.theory),
      Subject(id: 'sub_cc_lab', name: 'Lab: CC', type: SubjectType.lab),
      Subject(id: 'sub_cv_nlp_lab', name: 'CV/NLP Lab', type: SubjectType.lab),
      Subject(id: 'sub_project', name: 'PROJECT', type: SubjectType.project),
      Subject(id: 'sub_library', name: 'LIBRARY', type: SubjectType.library),
      Subject(id: 'sub_sports', name: 'SPORTS', type: SubjectType.sports),
    ];

    for (final s in subjects) {
      subjectsBox.put(s.id, s);
    }

    // ============ MONDAY ============
    _addSlots(timetableBox, DayOfWeek.monday, [
      _slot(0, 'sub_mdm', 'ET-406'),
      _slot(1, 'sub_pe2', 'EL-203'),
      _slot(2, 'sub_pe3', 'ET-308'),
      _recess(3),
      _slot(4, 'sub_library', 'ET-303'),
      _slot(5, 'sub_nlp', 'ET-303'),
      _slot(6, 'sub_cc_lab', 'AIDS-LAB-3'),
      _slot(7, 'sub_cc_lab', 'AIDS-LAB-3'),
    ]);

    // ============ TUESDAY ============
    _addSlots(timetableBox, DayOfWeek.tuesday, [
      _slot(0, 'sub_mdm', 'ET-406'),
      _slot(1, 'sub_pe2_lab', 'AIDS-LAB-5'),
      _slot(2, 'sub_pe2_lab', 'AIDS-LAB-5'),
      _recess(3),
      _slot(4, 'sub_cc_lab', 'CSE-IOT-LAB-1'),
      _slot(5, 'sub_cc_lab', 'CSE-IOT-LAB-1'),
      _slot(6, 'sub_nlp', 'ET-303'),
      _slot(7, 'sub_cv', 'ET-303'),
    ]);

    // ============ WEDNESDAY ============
    _addSlots(timetableBox, DayOfWeek.wednesday, [
      _slot(0, null, ''), // Free
      _slot(1, 'sub_mdm', 'ET-406'),
      _slot(2, 'sub_pe2', 'EL-203'),
      _recess(3),
      _slot(4, 'sub_cv', 'ET-303'),
      _slot(5, 'sub_dtrm', 'ET-303'),
      _slot(6, 'sub_cv_nlp_lab', 'AIDS-LAB-2'),
      _slot(7, 'sub_cv_nlp_lab', 'AIDS-LAB-2'),
    ]);

    // ============ THURSDAY ============
    _addSlots(timetableBox, DayOfWeek.thursday, [
      _slot(0, null, ''), // Free
      _slot(1, 'sub_pe3_lab', 'AIDS-LAB-3'),
      _slot(2, 'sub_pe3_lab', 'AIDS-LAB-3'),
      _recess(3),
      _slot(4, 'sub_cv_nlp_lab', 'AIDS-LAB-2'),
      _slot(5, 'sub_cv_nlp_lab', 'AIDS-LAB-2'),
      _slot(6, 'sub_pe3', 'ET-308'),
      _slot(7, 'sub_project', 'PROJECT PHASE'),
    ]);

    // ============ FRIDAY (Recess at period 4) ============
    _addSlots(timetableBox, DayOfWeek.friday, [
      _slot(0, null, ''), // Free
      _slot(1, 'sub_project', 'PROJECT PHASE'),
      _slot(2, 'sub_dtrm', 'ET-303'),
      _slot(3, 'sub_cv', 'ET-303'),
      _recess(4), // Recess shifted to period 4 on Friday
      _slot(5, 'sub_pe2', 'CT-LAB-4'),
      _slot(6, 'sub_nlp', 'ET-303'),
      _slot(7, 'sub_sports', 'SPORTS'),
    ]);
  }

  static void _addSlots(
    Box<TimetableSlot> box,
    DayOfWeek day,
    List<TimetableSlot> slots,
  ) {
    for (final slot in slots) {
      box.add(TimetableSlot(
        id: '${day.name}_${slot.periodNumber}',
        day: day,
        periodNumber: slot.periodNumber,
        subjectId: slot.subjectId,
        roomNo: slot.roomNo,
        isRecess: slot.isRecess,
      ));
    }
  }

  static TimetableSlot _slot(int period, String? subjectId, String room) {
    return TimetableSlot(
      id: '',
      day: DayOfWeek.monday, // placeholder
      periodNumber: period,
      subjectId: subjectId,
      roomNo: room,
    );
  }

  static TimetableSlot _recess(int period) {
    return TimetableSlot(
      id: '',
      day: DayOfWeek.monday, // placeholder
      periodNumber: period,
      isRecess: true,
    );
  }
}