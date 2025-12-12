import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_colors.dart';
import '../models/budget_item.dart';
import '../services/budget_service.dart';

class BudgetTrackerScreen extends StatefulWidget {
  const BudgetTrackerScreen({super.key});

  @override
  State<BudgetTrackerScreen> createState() => _BudgetTrackerScreenState();
}

class _BudgetTrackerScreenState extends State<BudgetTrackerScreen> {
  final BudgetService _budgetService = BudgetService();
  List<BudgetItem> _budgetItems = [];
  double _totalPlanned = 0.0;
  double _totalActual = 0.0;
  double _remainingBudget = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final items = await _budgetService.getBudgetItems();
    final planned = await _budgetService.getTotalPlannedAmount();
    final actual = await _budgetService.getTotalActualAmount();
    final remaining = await _budgetService.getRemainingBudget();
    
    setState(() {
      _budgetItems = items;
      _totalPlanned = planned;
      _totalActual = actual;
      _remainingBudget = remaining;
    });
  }

  Future<void> _addBudgetItem() async {
    final result = await showDialog<BudgetItem>(
      context: context,
      builder: (context) => const AddBudgetItemDialog(),
    );

    if (result != null) {
      await _budgetService.addBudgetItem(result);
      _loadData();
    }
  }

  Future<void> _editBudgetItem(BudgetItem item) async {
    final result = await showDialog<BudgetItem>(
      context: context,
      builder: (context) => EditBudgetItemDialog(item: item),
    );

    if (result != null) {
      await _budgetService.updateBudgetItem(result);
      _loadData();
    }
  }

  Future<void> _deleteBudgetItem(BudgetItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить статью'),
        content: Text('Удалить "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _budgetService.deleteBudgetItem(item.id);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Трекер бюджета'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Сводка бюджета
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
                  'Общий бюджет',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₽${_totalPlanned.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildBudgetSummaryItem(
                      'Потрачено',
                      '₽${_totalActual.toStringAsFixed(2)}',
                      Colors.white,
                    ),
                    _buildBudgetSummaryItem(
                      'Остаток',
                      '₽${_remainingBudget.toStringAsFixed(2)}',
                      _remainingBudget >= 0 ? Colors.green : Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Прогресс-бар
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Прогресс расходов',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _totalPlanned > 0 ? (_totalActual / _totalPlanned).clamp(0.0, 1.0) : 0.0,
                  backgroundColor: AppColors.divider,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _totalActual >= _totalPlanned ? AppColors.error : AppColors.success,
                  ),
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Text(
                  '${((_totalActual / _totalPlanned) * 100).clamp(0.0, 100.0).toStringAsFixed(1)}% от бюджета',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Список статей бюджета
          Expanded(
            child: _budgetItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 80,
                          color: AppColors.textSecondary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Нет статей бюджета',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Добавьте первую статью',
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
                    itemCount: _budgetItems.length,
                    itemBuilder: (context, index) {
                      final item = _budgetItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _getCategoryColor(item.category).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                item.categoryIcon,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.categoryName,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                '₽${item.amount.toStringAsFixed(2)} • ${item.isPlanned ? 'Планируемый' : 'Фактический'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: item.isPlanned ? AppColors.primary : AppColors.success,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (item.notes != null && item.notes!.isNotEmpty)
                                Text(
                                  item.notes!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary.withOpacity(0.7),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                                    Text('Редактировать'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 20),
                                    SizedBox(width: 8),
                                    Text('Удалить'),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'edit') {
                                _editBudgetItem(item);
                              } else if (value == 'delete') {
                                _deleteBudgetItem(item);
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
        onPressed: _addBudgetItem,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBudgetSummaryItem(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(BudgetCategory category) {
    switch (category) {
      case BudgetCategory.packingMaterials:
        return AppColors.primary;
      case BudgetCategory.movingServices:
        return AppColors.accent;
      case BudgetCategory.transportation:
        return AppColors.success;
      case BudgetCategory.insurance:
        return AppColors.warning;
      case BudgetCategory.storage:
        return AppColors.error;
      case BudgetCategory.cleaning:
        return AppColors.primaryDark;
      case BudgetCategory.utilities:
        return AppColors.accent;
      case BudgetCategory.furniture:
        return AppColors.success;
      case BudgetCategory.other:
        return AppColors.textSecondary;
    }
  }
}

class AddBudgetItemDialog extends StatefulWidget {
  const AddBudgetItemDialog({super.key});

  @override
  State<AddBudgetItemDialog> createState() => _AddBudgetItemDialogState();
}

class _AddBudgetItemDialogState extends State<AddBudgetItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  BudgetCategory _selectedCategory = BudgetCategory.packingMaterials;
  bool _isPlanned = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Добавить статью бюджета'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Название',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите название';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Сумма (₽)',
                border: OutlineInputBorder(),
                prefixText: '₽',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите сумму';
                }
                if (double.tryParse(value) == null) {
                  return 'Введите корректную сумму';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BudgetCategory>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Категория',
                border: OutlineInputBorder(),
              ),
              items: BudgetCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Text(category.icon),
                      const SizedBox(width: 8),
                      Text(category.categoryName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Тип: '),
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Планируемый')),
                      ButtonSegment(value: false, label: Text('Фактический')),
                    ],
                    selected: {_isPlanned},
                    onSelectionChanged: (Set<bool> newSelection) {
                      setState(() {
                        _isPlanned = newSelection.first;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Заметки (необязательно)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final item = BudgetItem(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: _titleController.text.trim(),
                amount: double.parse(_amountController.text),
                category: _selectedCategory,
                date: _selectedDate,
                notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
                isPlanned: _isPlanned,
              );
              Navigator.of(context).pop(item);
            }
          },
          child: const Text('Добавить'),
        ),
      ],
    );
  }
}

class EditBudgetItemDialog extends StatefulWidget {
  final BudgetItem item;

  const EditBudgetItemDialog({super.key, required this.item});

  @override
  State<EditBudgetItemDialog> createState() => _EditBudgetItemDialogState();
}

class _EditBudgetItemDialogState extends State<EditBudgetItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late BudgetCategory _selectedCategory;
  late bool _isPlanned;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item.title);
    _amountController = TextEditingController(text: widget.item.amount.toString());
    _notesController = TextEditingController(text: widget.item.notes ?? '');
    _selectedCategory = widget.item.category;
    _isPlanned = widget.item.isPlanned;
    _selectedDate = widget.item.date;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Редактировать статью бюджета'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Название',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите название';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Сумма (₽)',
                border: OutlineInputBorder(),
                prefixText: '₽',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Введите сумму';
                }
                if (double.tryParse(value) == null) {
                  return 'Введите корректную сумму';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BudgetCategory>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Категория',
                border: OutlineInputBorder(),
              ),
              items: BudgetCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Row(
                    children: [
                      Text(category.icon),
                      const SizedBox(width: 8),
                      Text(category.categoryName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Тип: '),
                Expanded(
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Планируемый')),
                      ButtonSegment(value: false, label: Text('Фактический')),
                    ],
                    selected: {_isPlanned},
                    onSelectionChanged: (Set<bool> newSelection) {
                      setState(() {
                        _isPlanned = newSelection.first;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Заметки (необязательно)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final item = BudgetItem(
                id: widget.item.id,
                title: _titleController.text.trim(),
                amount: double.parse(_amountController.text),
                category: _selectedCategory,
                date: _selectedDate,
                notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
                isPlanned: _isPlanned,
              );
              Navigator.of(context).pop(item);
            }
          },
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

