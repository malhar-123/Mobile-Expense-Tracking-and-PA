import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import 'add_task_screen.dart';
import 'transaction_screen.dart';
import 'notes_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme; // ✅ added
  final bool isDarkMode;            // ✅ added

  const HomeScreen({
    Key? key,
    required this.onToggleTheme,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    final tasks = provider.tasks..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    final screens = [
      // --- TASKS TAB ---
      tasks.isEmpty
          ? const Center(child: Text("No tasks yet!"))
          : ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (ctx, i) {
          final t = tasks[i];
          return ListTile(
            title: Text(t.title),
            subtitle: Text(
              "${t.description}\n"
                  "${DateFormat('MMM d, h:mm a').format(t.dateTime)}"
                  "${t.repeat != RepeatType.none ? ' • ${t.repeat.name.toUpperCase()}' : ''}",
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => provider.deleteTask(t.id),
            ),
            leading: Checkbox(
              value: t.isDone,
              onChanged: (_) => provider.toggleDone(t.id),
            ),
          );
        },
      ),

      // --- TRANSACTIONS TAB ---
      TransactionScreen(),

      // --- NOTES TAB ---
      NotesScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? "MyTask Assistant"
              : _selectedIndex == 1
              ? "My Transactions"
              : "My Notes",
        ),
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),

      body: screens[_selectedIndex],

      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddTaskScreen()),
        ),
        child: const Icon(Icons.add),
      )
          : null,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: "Tasks",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.attach_money),
            label: "Transactions",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.note),
            label: "Notes",
          ),
        ],
      ),
    );
  }
}
