import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/budget_item.dart';

class BudgetService {
  static const String _key = 'budget_items';

  Future<List<BudgetItem>> getBudgetItems() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = prefs.getStringList(_key) ?? [];
    
    return itemsJson
        .map((json) => BudgetItem.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> addBudgetItem(BudgetItem item) async {
    final items = await getBudgetItems();
    items.add(item);
    await _saveBudgetItems(items);
  }

  Future<void> updateBudgetItem(BudgetItem item) async {
    final items = await getBudgetItems();
    final index = items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      items[index] = item;
      await _saveBudgetItems(items);
    }
  }

  Future<void> deleteBudgetItem(String id) async {
    final items = await getBudgetItems();
    items.removeWhere((item) => item.id == id);
    await _saveBudgetItems(items);
  }

  Future<void> _saveBudgetItems(List<BudgetItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = items
        .map((item) => jsonEncode(item.toJson()))
        .toList();
    await prefs.setStringList(_key, itemsJson);
  }

  // Получить общую сумму планируемых расходов
  Future<double> getTotalPlannedAmount() async {
    final items = await getBudgetItems();
    double total = 0.0;
    for (final item in items) {
      if (item.isPlanned) {
        total += item.amount;
      }
    }
    return total;
  }

  // Получить общую сумму фактических расходов
  Future<double> getTotalActualAmount() async {
    final items = await getBudgetItems();
    double total = 0.0;
    for (final item in items) {
      if (!item.isPlanned) {
        total += item.amount;
      }
    }
    return total;
  }

  // Получить расходы по категориям
  Future<Map<BudgetCategory, double>> getAmountsByCategory() async {
    final items = await getBudgetItems();
    final Map<BudgetCategory, double> amounts = {};
    
    for (final item in items) {
      final currentAmount = amounts[item.category] ?? 0.0;
      amounts[item.category] = currentAmount + item.amount;
    }
    
    return amounts;
  }

  // Получить остаток бюджета
  Future<double> getRemainingBudget() async {
    final planned = await getTotalPlannedAmount();
    final actual = await getTotalActualAmount();
    return planned - actual;
  }
}
