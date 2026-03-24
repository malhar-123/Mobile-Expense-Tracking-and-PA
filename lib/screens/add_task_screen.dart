import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../services/notification_service.dart';

class AddTaskScreen extends StatefulWidget {
  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _dateTime;

  // 👇 Add this line (step 1)
  RepeatType _repeat = RepeatType.none;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Task")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 10),

            // 👇 Date & time picker (unchanged)
            Row(
              children: [
                Text(_dateTime == null
                    ? "Pick Date & Time"
                    : DateFormat('MMM d, yyyy – h:mm a').format(_dateTime!)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (time != null) {
                        setState(() {
                          _dateTime = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                )
              ],
            ),

            const SizedBox(height: 20),

            // 👇 Step 2: Recurrence dropdown goes HERE
            const Text(
              "Repeat:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            DropdownButton<RepeatType>(
              value: _repeat,
              onChanged: (val) {
                setState(() {
                  _repeat = val!;
                });
              },
              items: const [
                DropdownMenuItem(
                    value: RepeatType.none, child: Text("Does not repeat")),
                DropdownMenuItem(value: RepeatType.daily, child: Text("Daily")),
                DropdownMenuItem(value: RepeatType.weekly, child: Text("Weekly")),
                DropdownMenuItem(
                    value: RepeatType.monthly, child: Text("Monthly")),
              ],
            ),

            const Spacer(),

            // 👇 Save Task button
            ElevatedButton(
              onPressed: () {
                if (_titleCtrl.text.isEmpty || _dateTime == null) return;
                final task = Task(
                  id: const Uuid().v4(),
                  title: _titleCtrl.text,
                  description: _descCtrl.text,
                  dateTime: _dateTime!,
                  repeat: _repeat, // ✅ include repeat here
                );

                Provider.of<TaskProvider>(context, listen: false).addTask(task);

                NotificationService.showNotification(
                  title: "Task Reminder",
                  body: _titleCtrl.text,
                  scheduledTime: _dateTime!,
                  repeat: _repeat, // ✅ pass repeat to notification
                );

                Navigator.pop(context);
              },
              child: const Text("Save Task"),
            ),
          ],
        ),
      ),
    );
  }
}
