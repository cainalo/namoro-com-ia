import 'package:flutter/material.dart';

import 'screens/student_home.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UFSCarPlannerApp());
}

class UFSCarPlannerApp extends StatelessWidget {
  const UFSCarPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UFSCar Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const StudentHome(),
    );
  }
}
