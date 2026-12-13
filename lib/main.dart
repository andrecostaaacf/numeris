import 'package:flutter/material.dart';

import 'core/app_state.dart';
import 'screens/home_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(NumerisApp(state: state));
}

class NumerisApp extends StatelessWidget {
  const NumerisApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => MaterialApp(
      title: 'Numeris',
      debugShowCheckedModeBanner: false,
      themeMode: state.themeMode,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: HomeScreen(state: state),
    ),
  );
}
