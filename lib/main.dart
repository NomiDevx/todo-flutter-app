import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todomobileapp/providers/todo_provider.dart';
import 'package:todomobileapp/screens/add_new_task.dart';
import 'package:todomobileapp/screens/home_screen.dart';
import 'package:todomobileapp/screens/splash_screen.dart';
import 'package:todomobileapp/services/notifcation_service.dart';
import 'package:todomobileapp/theme/theme.dart';

void main() async{

  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notifications
  await NotificationService.initialize();
  await NotificationService.createNotificationChannel();
  await NotificationService.requestPermissions();
  
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => TodoProvider())],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AnimatedSplashScreen(
        duration: Duration(seconds: 2),
        nextScreen: HomeScreen(),
      ),
      routes: {'/addNewTask': (context) => const AddNewTask()},
    );
  }
}
