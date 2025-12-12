import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/box.dart';
import '../services/box_service.dart';

class BoxesItemsScreen extends StatefulWidget {
  const BoxesItemsScreen({super.key});

  @override
  State<BoxesItemsScreen> createState() => _BoxesItemsScreenState();
}

class _BoxesItemsScreenState extends State<BoxesItemsScreen> {
  final BoxService _boxService = BoxService();
  List<Box> _boxes = [];

  @override
  void initState() {
    super.initState();
    _loadBoxes();
  }

  Future<void> _loadBoxes() async {
    final boxes = await _boxService.getBoxes();
    setState(() {
      _boxes = boxes;
    });
  }

  Future<void> _addBox() async {
    final result = await showDialog<Box>(
      context: context,
      builder: (context) => const AddEditBoxDialog(),
    );

    if (result != null) {
      await _boxService.addBox(result);
      _loadBoxes();
    }
  }

  Future<void> _editBox(Box box) async {
    final result = await showDialog<Box>(
      context: context,
      builder: (context) => AddEditBoxDialog(box: box),
    );

    if (result != null) {
      await _boxService.updateBox(result);
      _loadBoxes();
    }
  }

  Future<void> _deleteBox(Box box) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Box'),
        content: Text('Are you sure you want to delete "${box.name}"?'),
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
      await _boxService.deleteBox(box.id);
      _loadBoxes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Boxes & Items'),
        backgroundColor: AppColors.primary,
      ),
      body: _boxes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 80,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No boxes yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first box to get started',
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
              itemCount: _boxes.length,
              itemBuilder: (context, index) {
                final box = _boxes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _getBoxColor(box.colorIndex),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '📦',
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                    title: Text(
                      box.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          box.items.isEmpty ? 'No items' : box.items.join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: box.status == 'Ready'
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            box.status,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: box.status == 'Ready'
                                  ? AppColors.success
                                  : AppColors.warning,
                            ),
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
                          _editBox(box);
                        } else if (value == 'delete') {
                          _deleteBox(box);
                        }
                      },
                    ),
                    onTap: () => _editBox(box),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addBox,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Color _getBoxColor(int colorIndex) {
    final colors = [
      AppColors.primary,
      AppColors.accent,
      AppColors.success,
      AppColors.warning,
      AppColors.error,
      AppColors.primaryDark,
    ];
    return colors[colorIndex % colors.length];
  }
}

class AddEditBoxDialog extends StatefulWidget {
  final Box? box;

  const AddEditBoxDialog({super.key, this.box});

  @override
  State<AddEditBoxDialog> createState() => _AddEditBoxDialogState();
}

class _AddEditBoxDialogState extends State<AddEditBoxDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _itemsController = TextEditingController();
  String _status = 'In Progress';
  int _colorIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.box != null) {
      _nameController.text = widget.box!.name;
      _itemsController.text = widget.box!.items.join(', ');
      _status = widget.box!.status;
      _colorIndex = widget.box!.colorIndex;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _itemsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.box == null ? 'Add Box' : 'Edit Box'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Box Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a box name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _itemsController,
              decoration: const InputDecoration(
                labelText: 'Items (comma separated)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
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
                DropdownMenuItem(value: 'Ready', child: Text('Ready')),
              ],
              onChanged: (value) {
                setState(() {
                  _status = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Color: '),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: List.generate(6, (index) {
                      final colors = [
                        AppColors.primary,
                        AppColors.accent,
                        AppColors.success,
                        AppColors.warning,
                        AppColors.error,
                        AppColors.primaryDark,
                      ];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _colorIndex = index;
                          });
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: colors[index],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _colorIndex == index
                                  ? Colors.black
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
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
              final items = _itemsController.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();

              final box = Box(
                id: widget.box?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                name: _nameController.text.trim(),
                items: items,
                status: _status,
                colorIndex: _colorIndex,
              );

              Navigator.of(context).pop(box);
            }
          },
          child: Text(widget.box == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}

