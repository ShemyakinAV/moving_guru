class Box {
  final String id;
  final String name;
  final List<String> items;
  final String status;
  final int colorIndex;

  Box({
    required this.id,
    required this.name,
    required this.items,
    required this.status,
    required this.colorIndex,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'items': items,
      'status': status,
      'colorIndex': colorIndex,
    };
  }

  factory Box.fromJson(Map<String, dynamic> json) {
    return Box(
      id: json['id'],
      name: json['name'],
      items: List<String>.from(json['items']),
      status: json['status'],
      colorIndex: json['colorIndex'],
    );
  }
}

