import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/models.dart';
import 'data/database_service.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register all adapters (NO build_runner needed!)
  Hive.registerAdapter(SubjectAdapter());
  Hive.registerAdapter(TimetableSlotAdapter());
  Hive.registerAdapter(AttendanceLogAdapter());
  Hive.registerAdapter(DailyOverrideAdapter());
  
  // Initialize database and seed timetable on first run
  await DatabaseService.instance.initialize();
  
  runApp(const ProviderScope(child: BunkrApp()));
}

class BunkrApp extends StatelessWidget {
  const BunkrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bunkr',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        colorScheme: ColorScheme.dark(
          primary: Colors.deepPurpleAccent,
          secondary: Colors.tealAccent,
          surface: const Color(0xFF1A1F3A),
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}