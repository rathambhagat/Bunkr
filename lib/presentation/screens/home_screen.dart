import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../data/database_service.dart';
import '../../data/models.dart';
import '../widgets/today_class_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService.instance;

  @override
  Widget build(BuildContext context) {
    final overall = _db.getOverallPercentage();
    final todayClasses = _db.getTodayClasses();
    final accentColor = _getAccentColor(overall);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ============ HEADER ============
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Good day, Champ 🎯',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ).animate().fadeIn().slideX(begin: -0.2),
                    const SizedBox(height: 4),
                    Text(
                      'Bunkr',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.3),
                  ],
                ),
              ),
            ),

            // ============ OVERALL ATTENDANCE CARD ============
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: _OverallCard(overall: overall, accentColor: accentColor)
                    .animate()
                    .fadeIn(delay: 400.ms)
                    .scale(begin: const Offset(0.9, 0.9)),
              ),
            ),

            // ============ TODAY'S CLASSES ============
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Text(
                  "Today's Schedule",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ).animate().fadeIn(delay: 600.ms),
              ),
            ),

            if (todayClasses.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Text(
                      _getCurrentDayMessage(),
                      style: const TextStyle(color: Colors.white54, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final slot = todayClasses[index];
                      return TodayClassCard(slot: slot)
                          .animate()
                          .fadeIn(delay: (700 + (index * 100)).ms)
                          .slideX(begin: 0.15);
                    },
                    childCount: todayClasses.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Color _getAccentColor(double percentage) {
    if (percentage > 85) return const Color(0xFF10E6A6); // Emerald
    if (percentage >= 75) return const Color(0xFFFFD166); // Amber
    return const Color(0xFFFF6B6B); // Crimson
  }

  String _getCurrentDayMessage() {
    final weekday = DateTime.now().weekday;
    if (weekday == 6 || weekday == 7) {
      return "It's the weekend! Time to recharge 🌴";
    }
    return "No classes scheduled for today";
  }
}

// ============ OVERALL ATTENDANCE CARD ============
class _OverallCard extends StatelessWidget {
  final double overall;
  final Color accentColor;

  const _OverallCard({required this.overall, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.15),
            accentColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          // Circular Progress
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: overall / 100,
                    strokeWidth: 8,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation(accentColor),
                  ),
                ),
                Text(
                  '${overall.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overall Attendance',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getStatusText(overall),
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getSubtext(overall),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(double p) {
    if (p > 85) return 'You\'re safe! 🎉';
    if (p >= 75) return 'Hold the line ⚠️';
    return 'Danger zone! 🚨';
  }

  String _getSubtext(double p) {
    if (p > 85) return 'Keep it up, champion';
    if (p >= 75) return 'Stay above 75%';
    return 'Attend more classes!';
  }
}