import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/checklist.dart';
import '../services/checklist_service.dart';

class ChecklistsScreen extends StatefulWidget {
  const ChecklistsScreen({super.key});

  @override
  State<ChecklistsScreen> createState() => _ChecklistsScreenState();
}

class _ChecklistsScreenState extends State<ChecklistsScreen> {
  final ChecklistService _checklistService = ChecklistService();
  List<Checklist> _checklists = [];

  @override
  void initState() {
    super.initState();
    _loadChecklists();
  }

  Future<void> _loadChecklists() async {
    final checklists = await _checklistService.getChecklists();
    setState(() {
      _checklists = checklists;
    });
  }

  Future<void> _addChecklist() async {
    final result = await showDialog<Checklist>(
      context: context,
      builder: (context) => const AddEditChecklistDialog(),
    );

    if (result != null) {
      await _checklistService.addChecklist(result);
      _loadChecklists();
    }
  }

  Future<void> _editChecklist(Checklist checklist) async {
    final result = await showDialog<Checklist>(
      context: context,
      builder: (context) => AddEditChecklistDialog(checklist: checklist),
    );

    if (result != null) {
      await _checklistService.updateChecklist(result);
      _loadChecklists();
    }
  }

  Future<void> _deleteChecklist(Checklist checklist) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Checklist'),
        content: Text('Are you sure you want to delete "${checklist.title}"?'),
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
      await _checklistService.deleteChecklist(checklist.id);
      _loadChecklists();
    }
  }

  Future<void> _toggleTask(Checklist checklist, int taskIndex) async {
    final updatedTasks = List<ChecklistTask>.from(checklist.tasks);
    updatedTasks[taskIndex] = ChecklistTask(
      title: updatedTasks[taskIndex].title,
      isCompleted: !updatedTasks[taskIndex].isCompleted,
    );

    final updatedChecklist = Checklist(
      id: checklist.id,
      title: checklist.title,
      tasks: updatedTasks,
      isBuiltIn: checklist.isBuiltIn,
    );

    await _checklistService.updateChecklist(updatedChecklist);
    _loadChecklists();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checklists'),
        backgroundColor: AppColors.primary,
      ),
      body: _checklists.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.checklist,
                    size: 80,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No checklists yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first checklist to get started',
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
              itemCount: _checklists.length,
              itemBuilder: (context, index) {
                final checklist = _checklists[index];
                final completedTasks = checklist.tasks.where((task) => task.isCompleted).length;
                final totalTasks = checklist.tasks.length;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: checklist.isBuiltIn
                            ? AppColors.primary.withOpacity(0.1)
                            : AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Icon(
                          checklist.isBuiltIn ? Icons.star : Icons.checklist,
                          color: checklist.isBuiltIn ? AppColors.primary : AppColors.success,
                          size: 24,
                        ),
                      ),
                    ),
                    title: Text(
                      checklist.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$completedTasks of $totalTasks completed',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: totalTasks > 0 ? completedTasks / totalTasks : 0,
                          backgroundColor: AppColors.divider,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            completedTasks == totalTasks ? AppColors.success : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'view',
                          child: Row(
                            children: [
                              Icon(Icons.visibility, size: 20),
                              SizedBox(width: 8),
                              Text('View'),
                            ],
                          ),
                        ),
                        if (!checklist.isBuiltIn) ...[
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
                      ],
                      onSelected: (value) {
                        if (value == 'view') {
                          _viewChecklist(checklist);
                        } else if (value == 'edit' && !checklist.isBuiltIn) {
                          _editChecklist(checklist);
                        } else if (value == 'delete' && !checklist.isBuiltIn) {
                          _deleteChecklist(checklist);
                        }
                      },
                    ),
                    onTap: () => _viewChecklist(checklist),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addChecklist,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _viewChecklist(Checklist checklist) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChecklistDetailScreen(
          checklist: checklist,
          onUpdate: _loadChecklists,
        ),
      ),
    );
  }
}

class ChecklistDetailScreen extends StatefulWidget {
  final Checklist checklist;
  final VoidCallback onUpdate;

  const ChecklistDetailScreen({
    super.key,
    required this.checklist,
    required this.onUpdate,
  });

  @override
  State<ChecklistDetailScreen> createState() => _ChecklistDetailScreenState();
}

class _ChecklistDetailScreenState extends State<ChecklistDetailScreen> {
  late Checklist _checklist;

  @override
  void initState() {
    super.initState();
    _checklist = widget.checklist;
  }

  Future<void> _toggleTask(int taskIndex) async {
    final updatedTasks = List<ChecklistTask>.from(_checklist.tasks);
    updatedTasks[taskIndex] = ChecklistTask(
      title: updatedTasks[taskIndex].title,
      isCompleted: !updatedTasks[taskIndex].isCompleted,
    );

    final updatedChecklist = Checklist(
      id: _checklist.id,
      title: _checklist.title,
      tasks: updatedTasks,
      isBuiltIn: _checklist.isBuiltIn,
    );

    final checklistService = ChecklistService();
    await checklistService.updateChecklist(updatedChecklist);
    
    setState(() {
      _checklist = updatedChecklist;
    });
    
    widget.onUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_checklist.title),
        backgroundColor: AppColors.primary,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _checklist.tasks.length,
        itemBuilder: (context, index) {
          final task = _checklist.tasks[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: CheckboxListTile(
              value: task.isCompleted,
              onChanged: (value) => _toggleTask(index),
              title: Text(
                task.title,
                style: TextStyle(
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  color: task.isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
                ),
              ),
              activeColor: AppColors.success,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          );
        },
      ),
    );
  }
}

class AddEditChecklistDialog extends StatefulWidget {
  final Checklist? checklist;

  const AddEditChecklistDialog({super.key, this.checklist});

  @override
  State<AddEditChecklistDialog> createState() => _AddEditChecklistDialogState();
}

class _AddEditChecklistDialogState extends State<AddEditChecklistDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final List<TextEditingController> _taskControllers = [TextEditingController()];

  @override
  void initState() {
    super.initState();
    if (widget.checklist != null) {
      _titleController.text = widget.checklist!.title;
      _taskControllers.clear();
      for (final task in widget.checklist!.tasks) {
        _taskControllers.add(TextEditingController(text: task.title));
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final controller in _taskControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addTask() {
    setState(() {
      _taskControllers.add(TextEditingController());
    });
  }

  void _removeTask(int index) {
    if (_taskControllers.length > 1) {
      setState(() {
        _taskControllers[index].dispose();
        _taskControllers.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.checklist == null ? 'Add Checklist' : 'Edit Checklist'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Checklist Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a checklist title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Tasks:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...List.generate(_taskControllers.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _taskControllers[index],
                        decoration: InputDecoration(
                          labelText: 'Task ${index + 1}',
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a task';
                          }
                          return null;
                        },
                      ),
                    ),
                    if (_taskControllers.length > 1)
                      IconButton(
                        onPressed: () => _removeTask(index),
                        icon: const Icon(Icons.remove_circle, color: AppColors.error),
                      ),
                  ],
                ),
              );
            }),
            TextButton.icon(
              onPressed: _addTask,
              icon: const Icon(Icons.add),
              label: const Text('Add Task'),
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
              final tasks = _taskControllers
                  .map((controller) => ChecklistTask(
                        title: controller.text.trim(),
                        isCompleted: false,
                      ))
                  .where((task) => task.title.isNotEmpty)
                  .toList();

              final checklist = Checklist(
                id: widget.checklist?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                title: _titleController.text.trim(),
                tasks: tasks,
                isBuiltIn: false,
              );

              Navigator.of(context).pop(checklist);
            }
          },
          child: Text(widget.checklist == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}

