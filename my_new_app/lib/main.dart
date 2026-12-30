import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'To-Do List',
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: const TodoHomePage(),
    );
  }
}

// To-Do Home Page
class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  // Controllers
  final TextEditingController taskController = TextEditingController();

  final TextEditingController dateController = TextEditingController();

  final TextEditingController priorityController = TextEditingController();

  // Task List
  List<Map<String, String>> tasks = [];

  // Add Task
  void addTask() {
    if (taskController.text.trim().isEmpty ||
        dateController.text.trim().isEmpty ||
        priorityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    setState(() {
      tasks.add({
        'task': taskController.text.trim(),
        'date': dateController.text.trim(),
        'priority': priorityController.text.trim(),
        'done': 'no',
      });
    });

    clearFields();
  }

  // Clear Fields
  void clearFields() {
    taskController.clear();
    dateController.clear();
    priorityController.clear();
  }

  // Delete Task
  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  // Edit Task
  void editTask(int index) {
    taskController.text = tasks[index]['task']!;
    dateController.text = tasks[index]['date']!;
    priorityController.text = tasks[index]['priority']!;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Task'),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: taskController,
                decoration: const InputDecoration(labelText: 'Task Name'),
              ),

              TextField(
                controller: dateController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(labelText: 'Due Date'),
              ),

              TextField(
                controller: priorityController,
                decoration: const InputDecoration(labelText: 'Priority'),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                clearFields();
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                if (taskController.text.trim().isEmpty ||
                    dateController.text.trim().isEmpty ||
                    priorityController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please fill all fields")),
                  );
                  return;
                }

                setState(() {
                  tasks[index] = {
                    'task': taskController.text.trim(),
                    'date': dateController.text.trim(),
                    'priority': priorityController.text.trim(),
                    'done': tasks[index]['done']!,
                  };
                });

                clearFields();
                Navigator.pop(context);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  // Dispose Controllers
  @override
  void dispose() {
    taskController.dispose();
    dateController.dispose();
    priorityController.dispose();
    super.dispose();
  }

  // Build UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do List'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // Task Name
            TextField(
              controller: taskController,
              decoration: const InputDecoration(
                labelText: 'Task Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.task),
              ),
            ),

            const SizedBox(height: 12),

            // Due Date
            TextField(
              controller: dateController,
              keyboardType: TextInputType.datetime,
              decoration: const InputDecoration(
                labelText: 'Due Date',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
            ),

            const SizedBox(height: 12),

            // Priority
            TextField(
              controller: priorityController,
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),
            ),

            const SizedBox(height: 20),

            // Add Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addTask,
                child: const Text('Add Task'),
              ),
            ),

            const SizedBox(height: 20),

            // Task List Heading
            const Text(
              'Task List',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // Display Task List
            Expanded(
              child: tasks.isEmpty
                  ? const Center(child: Text('No task added yet'))
                  : ListView.builder(
                      itemCount: tasks.length,

                      itemBuilder: (context, index) {
                        return Card(
                          child: ListTile(
                            // Task Number
                            leading: CircleAvatar(child: Text('${index + 1}')),

                            // Task Name
                            title: Text(
                              tasks[index]['task']!,
                              style: TextStyle(
                                decoration: tasks[index]['done'] == 'yes'
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),

                            // Task Details
                            subtitle: Text(
                              'Date: ${tasks[index]['date']} | '
                              'Priority: ${tasks[index]['priority']}',
                            ),

                            // Edit and Delete Buttons
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Done Button
                                IconButton(
                                  icon: Icon(
                                    tasks[index]['done'] == 'yes'
                                        ? Icons.check_circle
                                        : Icons.check_circle_outline,
                                    color: Colors.green,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      tasks[index]['done'] =
                                          tasks[index]['done'] == 'yes'
                                          ? 'no'
                                          : 'yes';
                                    });
                                  },
                                ),

                                // Edit Button
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () {
                                    editTask(index);
                                  },
                                ),

                                // Delete Button
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    deleteTask(index);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
