import 'package:flutter/material.dart';
import 'package:flutter_todo_minimal/controller/theme_controller.dart';
import 'package:flutter_todo_minimal/data/db.dart';
import 'package:flutter_todo_minimal/features/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initDB();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: themeModeNotifier,
      builder: (context, value, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,

          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Color(0xff2563eb)),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Color(0xff2563eb),
              brightness: Brightness.dark,
            ),
          ),
          themeMode: value,

          home: MainScreen(),
        );
      },
    );
  }
}
