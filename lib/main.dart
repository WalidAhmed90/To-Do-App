import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'task_model.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());
  await Hive.openBox<Task>('tasks');

  runApp(const MyApp());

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
      home: const TodoScreen(),
    );
  }
}

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen>
    with SingleTickerProviderStateMixin {
  final List<Task> _task = [];
  late TabController _tabController;

  final TextEditingController _controller = TextEditingController();
  String _selectPriority = "Low";
  DateTime? _selectDate;

  final Box<Task> taskBox = Hive.box<Task>('tasks');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _addTask() {
    if (_controller.text.isEmpty) return;

      taskBox.add(
        Task(
          title: _controller.text,
          priority: _selectPriority,
          deadline: _selectDate,
        ),
      );

      _controller.clear();
      _selectPriority = "Low";
      _selectDate = null;

    Navigator.pop(context);
  }

  void _toggleTask(Task task) {

    task.isCompleted = !task.isCompleted;
    task.save();

  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Task'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: InputDecoration(labelText: 'Task Title'),
              ),
              SizedBox(height: 12),
              DropdownButton<String>(
                value: _selectPriority,
                isExpanded: true,
                items: ["Low", "Medium", "High"]
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text("Priority: $p"),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectPriority = value!;
                  });
                },
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    _selectDate == null
                        ? "No deadline"
                        : _selectDate!.toLocal().toString().split(' ')[0],
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.calendar_month),
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          _selectDate = picked;
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(onPressed: _addTask, child: Text("Add")),
        ],
      ),
    );
  }

  List<Task> _filterTasks(int tabIndex, List<Task> allTasks) {
    if (tabIndex == 1) {
      return allTasks.where((t) => t.isCompleted).toList();
    } else if (tabIndex == 2) {
      return allTasks.where((t) => !t.isCompleted).toList();
    }

    return allTasks;
  }

  void _deleteTask(Task task){
      task.delete();
  }

  void _editTask(Task task) {
    if (_controller.text.isEmpty) return;

      task..title = _controller.text
      ..deadline = _selectDate
      ..priority = _selectPriority;

      task.save();

      _controller.clear();
      _selectPriority = "Low";
      _selectDate = null;
    Navigator.pop(context);
  }

  void _showEditTaskDialog(Task task) {
    _controller.text = task.title;
    _selectPriority = task.priority;
    _selectDate = task.deadline;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Task'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _controller,
                decoration: InputDecoration(labelText: 'Task Title'),
              ),
              SizedBox(height: 12),
              DropdownButton<String>(
                value: _selectPriority,
                isExpanded: true,
                items: ["Low", "Medium", "High"]
                    .map(
                      (p) => DropdownMenuItem(
                    value: p,
                    child: Text("Priority: $p"),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectPriority = value!;
                  });
                },
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    _selectDate == null
                        ? "No deadline"
                        : _selectDate!.toLocal().toString().split(' ')[0],
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.calendar_month),
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          _selectDate = picked;
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(onPressed:() {
            _editTask(task);
          }, child: Text("Save")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("To-Do List"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Completed"),
            Tab(text: "Pending"),
          ],
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: taskBox.listenable(),
        builder: (context, Box<Task> box , _) {
          final tasks = box.values.toList();

         return TabBarView(controller: _tabController, children: [
            _buildTaskList(0, tasks),
            _buildTaskList(1, tasks),
            _buildTaskList(2, tasks)
          ]);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskList(int tabIndex, List<Task> tasks) {
    final filtered = _filterTasks(tabIndex, tasks);
    if (filtered.isEmpty) {
      return Center(child: Text("No Task here!"));
    }

    return ListView.builder(
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final task = filtered[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Dismissible(
              key: Key(task.deadline.toString() + index.toString()),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Icon(Icons.delete, color: Colors.white),
              ),
            onDismissed:(d){
              _deleteTask(task);
            } ,
            child: ListTile(
              leading: Checkbox(
                value: task.isCompleted,
                onChanged: (val) => _toggleTask(task),
              ),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Priority: ${task.priority}"),
                  if(task.deadline != null)
                    Text("Deadline: ${task.deadline!.toLocal().toString().split(" ")[0]}")
                ],
              ),
              trailing: IconButton(onPressed:() {
                _showEditTaskDialog(task);
              }, icon: Icon(Icons.edit))
            ),
          ),
        );
      },
    );
  }
}
