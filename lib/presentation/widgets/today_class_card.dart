import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/database_service.dart';
import '../../data/models.dart';

class TodayClassCard extends StatefulWidget {
  final TimetableSlot slot;

  const TodayClassCard({super.key, required this.slot});

  @override
  State<TodayClassCard> createState() => _TodayClassCardState();
}

class _TodayClassCardState extends State<TodayClassCard> {
  final _db = DatabaseService.instance;
  AttendanceStatus? _markedStatus;

  @override
  Widget build(BuildContext context) {
    // Recess card
    if (widget.slot.isRecess) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
        ),
        child: const Row(
          children: [
            Icon(Icons.coffee, color: Colors.amber, size: 24),
            SizedBox(width: 12),
            Text(
              'Recess Break ☕',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    }

    // Free period
    if (widget.slot.subjectId == null) {
      return const SizedBox.shrink();
    }

    final subject = _db.getSubject(widget.slot.subjectId!);
    if (subject == null) return const SizedBox.shrink();

    final percentage = subject.percentage;
    final statusColor = _getStatusColor(percentage);

    return Dismissible(
      key: Key(widget.slot.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await _mark(AttendanceStatus.present);
        } else {
          await _mark(AttendanceStatus.bunk);
        }
        return false; // Don't actually dismiss
      },
      background: _SwipeBg(
        color: const Color(0xFF10E6A6),
        icon: Icons.check_circle,
        text: 'Present',
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _SwipeBg(
        color: const Color(0xFFFF6B6B),
        icon: Icons.bedtime,
        text: 'Bunk',
        alignment: Alignment.centerRight,
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: [
              statusColor.withOpacity(0.12),
              Colors.white.withOpacity(0.03),
            ],
          ),
          border: Border.all(color: statusColor.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              color: Colors.white54, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            widget.slot.roomNo,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            subject.type == SubjectType.lab
                                ? Icons.science
                                : Icons.menu_book,
                            color: Colors.white54,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            subject.type == SubjectType.lab ? 'Lab' : 'Theory',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Percentage badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 4 Action Buttons
            Row(
              children: [
                _ActionButton(
                  label: 'Present',
                  icon: Icons.check_circle_outline,
                  color: const Color(0xFF10E6A6),
                  isActive: _markedStatus == AttendanceStatus.present,
                  onTap: () => _mark(AttendanceStatus.present),
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  label: 'Absent',
                  icon: Icons.cancel_outlined,
                  color: const Color(0xFFFF6B6B),
                  isActive: _markedStatus == AttendanceStatus.absent,
                  onTap: () => _mark(AttendanceStatus.absent),
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  label: 'Bunk',
                  icon: Icons.bedtime_outlined,
                  color: const Color(0xFFFFD166),
                  isActive: _markedStatus == AttendanceStatus.bunk,
                  onTap: () => _mark(AttendanceStatus.bunk),
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  label: 'Cancel',
                  icon: Icons.cloud_off_outlined,
                  color: Colors.white54,
                  isActive: _markedStatus == AttendanceStatus.cancel,
                  onTap: () => _mark(AttendanceStatus.cancel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _mark(AttendanceStatus status) async {
    HapticFeedback.lightImpact();
    await _db.markAttendance(widget.slot.subjectId!, status);
    setState(() => _markedStatus = status);
  }

  Color _getStatusColor(double percentage) {
    if (percentage > 85) return const Color(0xFF10E6A6);
    if (percentage >= 75) return const Color(0xFFFFD166);
    return const Color(0xFFFF6B6B);
  }
}

// ============ ACTION BUTTON ============
class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? color.withOpacity(0.25) : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? color : Colors.white12,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isActive ? color : Colors.white54, size: 18),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? color : Colors.white54,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ SWIPE BACKGROUND ============
class _SwipeBg extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String text;
  final Alignment alignment;

  const _SwipeBg({
    required this.color,
    required this.icon,
    required this.text,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}