import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_colors.dart';
import '../models/move_task.dart';
import '../services/move_task_service.dart';

class MovePlannerScreen extends StatefulWidget {
  const MovePlannerScreen({super.key});

  @override
  State<MovePlannerScreen> createState() => _MovePlannerScreenState();
}

class _MovePlannerScreenState extends State<MovePlannerScreen> {
  final MoveTaskService _taskService = MoveTaskService();
  List<MoveTask> _tasks = [];
  DateTime? _movingDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final tasks = await _taskService.getTasks();
    final movingDate = await _taskService.getMovingDate();
    setState(() {
      _tasks = tasks;
      _movingDate = movingDate;
    });
  }

  Future<void> _setMovingDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _movingDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      await _taskService.setMovingDate(picked);
      setState(() {
        _movingDate = picked;
      });
    }
  }

  Future<void> _addTask() async {
    final result = await showDialog<MoveTask>(
      context: context,
      builder: (context) => AddEditTaskDialog(movingDate: _movingDate),
    );

    if (result != null) {
      await _taskService.addTask(result);
      _loadData();
    }
  }

  Future<void> _editTask(MoveTask task) async {
    final result = await showDialog<MoveTask>(
      context: context,
      builder: (context) => AddEditTaskDialog(
        task: task,
        movingDate: _movingDate,
      ),
    );

    if (result != null) {
      await _taskService.updateTask(result);
      _loadData();
    }
  }

  Future<void> _deleteTask(MoveTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _taskService.deleteTask(task.id);
      _loadData();
    }
  }

  Future<void> _toggleTaskStatus(MoveTask task) async {
    final updatedTask = MoveTask(
      id: task.id,
      title: task.title,
      dueDate: task.dueDate,
      status: task.status == 'Completed' ? 'In Progress' : 'Completed',
      reminder: task.reminder,
    );
    await _taskService.updateTask(updatedTask);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Move Planner'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Moving Date',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _movingDate != null
                      ? DateFormat('MMMM dd, yyyy').format(_movingDate!)
                      : 'Not set',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _setMovingDate,
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('Set Date'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.task_alt,
                          size: 80,
                          color: AppColors.textSecondary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first task to get started',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.status == 'Completed',
                            onChanged: (value) => _toggleTaskStatus(task),
                            activeColor: AppColors.success,
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              decoration: task.status == 'Completed'
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Due: ${DateFormat('MMM dd, yyyy').format(task.dueDate)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (task.reminder != null)
                                Text(
                                  'Reminder: ${DateFormat('MMM dd, yyyy HH:mm').format(task.reminder!)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.accent,
                                  ),
                                ),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 20),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 20),
                                    SizedBox(width: 8),
                                    Text('Delete'),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'edit') {
                                _editTask(task);
                              } else if (value == 'delete') {
                                _deleteTask(task);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class AddEditTaskDialog extends StatefulWidget {
  final MoveTask? task;
  final DateTime? movingDate;

  const AddEditTaskDialog({
    super.key,
    this.task,
    this.movingDate,
  });

  @override
  State<AddEditTaskDialog> createState() => _AddEditTaskDialogState();
}

class _AddEditTaskDialogState extends State<AddEditTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  DateTime _dueDate = DateTime.now();
  String _status = 'In Progress';
  DateTime? _reminder;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _dueDate = widget.task!.dueDate;
      _status = widget.task!.status;
      _reminder = widget.task!.reminder;
    } else if (widget.movingDate != null) {
      _dueDate = widget.movingDate!;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Due Date'),
              subtitle: Text(
                DateFormat('MMM dd, yyyy').format(_dueDate),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() {
                    _dueDate = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Reminder (Optional)'),
              subtitle: Text(
                _reminder != null
                    ? DateFormat('MMM dd, yyyy HH:mm').format(_reminder!)
                    : 'No reminder',
              ),
              trailing: const Icon(Icons.alarm),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _reminder ?? _dueDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (time != null) {
                    setState(() {
                      _reminder = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        time.hour,
                        time.minute,
                      );
                    });
                  }
                }
              },
            ),
            if (_reminder != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    _reminder = null;
                  });
                },
                child: const Text('Remove Reminder'),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                DropdownMenuItem(value: 'Completed', child: Text('Completed')),
              ],
              onChanged: (value) {
                setState(() {
                  _status = value!;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final task = MoveTask(
                id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                title: _titleController.text.trim(),
                dueDate: _dueDate,
                status: _status,
                reminder: _reminder,
              );

              Navigator.of(context).pop(task);
            }
          },
          child: Text(widget.task == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}

