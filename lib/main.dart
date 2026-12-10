import 'package:flutter/material.dart';

import 'immersive_mode.dart';
import 'screens/student_home.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await applyImmersiveMode();
  runApp(const UFSCarPlannerApp());
}

class UFSCarPlannerApp extends StatefulWidget {
  const UFSCarPlannerApp({super.key});

  @override
  State<UFSCarPlannerApp> createState() => _UFSCarPlannerAppState();
}

class _UFSCarPlannerAppState extends State<UFSCarPlannerApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Ao voltar do segundo plano, o Android pode ter restaurado as barras
    // do sistema: reaplica o modo imersivo para a barra flutuante do app
    // continuar sem ser tampada.
    if (state == AppLifecycleState.resumed) {
      applyImmersiveMode();
    }
  }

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
