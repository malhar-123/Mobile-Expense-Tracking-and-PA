import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/task_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/notes_provider.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(MyTaskApp());
}

class MyTaskApp extends StatefulWidget {
  @override
  State<MyTaskApp> createState() => _MyTaskAppState();
}

class _MyTaskAppState extends State<MyTaskApp> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()..loadTasks()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()..loadTransactions()),
        ChangeNotifierProvider(create: (_) => NotesProvider()..loadNotes()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MyTask Assistant',
        themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          brightness: Brightness.light,
          floatingActionButtonTheme:
          const FloatingActionButtonThemeData(backgroundColor: Colors.deepPurple),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.deepPurple,
          scaffoldBackgroundColor: const Color(0xFF121212),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E1E1E),
            elevation: 0,
          ),
          floatingActionButtonTheme:
          const FloatingActionButtonThemeData(backgroundColor: Colors.deepPurpleAccent),
        ),
        home: HomeScreen(
          onToggleTheme: () => setState(() => isDarkMode = !isDarkMode),
          isDarkMode: isDarkMode,
        ),
      ),
    );
  }
}
