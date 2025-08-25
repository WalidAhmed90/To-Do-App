import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:todo_app/core/hive_keys.dart';
import 'package:todo_app/presentation/screens/todo_screen.dart';
import 'package:todo_app/providers/task_provider.dart';

import 'data/models/task_model.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(TaskAdapter());
  await Hive.openBox<Task>(Hivekeys.taskBox);

  runApp(
    ChangeNotifierProvider(create: (_) => TaskProvider(),
      child: const MyApp(),
    )
  );

}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ToDo App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home:  TodoScreen(),
    );
  }
}


