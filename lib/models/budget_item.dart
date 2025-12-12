enum BudgetCategory {
  packingMaterials,
  movingServices,
  transportation,
  insurance,
  storage,
  cleaning,
  utilities,
  furniture,
  other;

  String get icon {
    switch (this) {
      case BudgetCategory.packingMaterials:
        return '📦';
      case BudgetCategory.movingServices:
        return '🚚';
      case BudgetCategory.transportation:
        return '🚗';
      case BudgetCategory.insurance:
        return '🛡️';
      case BudgetCategory.storage:
        return '🏪';
      case BudgetCategory.cleaning:
        return '🧹';
      case BudgetCategory.utilities:
        return '⚡';
      case BudgetCategory.furniture:
        return '🪑';
      case BudgetCategory.other:
        return '💰';
    }
  }

  String get categoryName {
    switch (this) {
      case BudgetCategory.packingMaterials:
        return 'Упаковочные материалы';
      case BudgetCategory.movingServices:
        return 'Услуги перевозчиков';
      case BudgetCategory.transportation:
        return 'Транспорт';
      case BudgetCategory.insurance:
        return 'Страхование';
      case BudgetCategory.storage:
        return 'Хранение';
      case BudgetCategory.cleaning:
        return 'Уборка';
      case BudgetCategory.utilities:
        return 'Коммунальные услуги';
      case BudgetCategory.furniture:
        return 'Мебель';
      case BudgetCategory.other:
        return 'Прочее';
    }
  }
}

class BudgetItem {
  final String id;
  final String title;
  final double amount;
  final BudgetCategory category;
  final DateTime date;
  final String? notes;
  final bool isPlanned; // true = планируемый, false = фактический

  BudgetItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
    required this.isPlanned,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.index,
      'date': date.millisecondsSinceEpoch,
      'notes': notes,
      'isPlanned': isPlanned,
    };
  }

  factory BudgetItem.fromJson(Map<String, dynamic> json) {
    return BudgetItem(
      id: json['id'],
      title: json['title'],
      amount: json['amount'].toDouble(),
      category: BudgetCategory.values[json['category']],
      date: DateTime.fromMillisecondsSinceEpoch(json['date']),
      notes: json['notes'],
      isPlanned: json['isPlanned'],
    );
  }

  String get categoryName {
    switch (category) {
      case BudgetCategory.packingMaterials:
        return 'Упаковочные материалы';
      case BudgetCategory.movingServices:
        return 'Услуги перевозчиков';
      case BudgetCategory.transportation:
        return 'Транспорт';
      case BudgetCategory.insurance:
        return 'Страхование';
      case BudgetCategory.storage:
        return 'Хранение';
      case BudgetCategory.cleaning:
        return 'Уборка';
      case BudgetCategory.utilities:
        return 'Коммунальные услуги';
      case BudgetCategory.furniture:
        return 'Мебель';
      case BudgetCategory.other:
        return 'Прочее';
    }
  }

  String get categoryIcon {
    switch (category) {
      case BudgetCategory.packingMaterials:
        return '📦';
      case BudgetCategory.movingServices:
        return '🚚';
      case BudgetCategory.transportation:
        return '🚗';
      case BudgetCategory.insurance:
        return '🛡️';
      case BudgetCategory.storage:
        return '🏪';
      case BudgetCategory.cleaning:
        return '🧹';
      case BudgetCategory.utilities:
        return '⚡';
      case BudgetCategory.furniture:
        return '🪑';
      case BudgetCategory.other:
        return '💰';
    }
  }
}
