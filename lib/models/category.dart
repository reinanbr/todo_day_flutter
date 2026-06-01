import 'dart:convert';

class TaskCategory {
  final String id;
  final String name;
  final String colorHex; // e.g. "6C5ECF"
  final String icon;     // emoji

  const TaskCategory({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.icon,
  });

  TaskCategory copyWith({
    String? name,
    String? colorHex,
    String? icon,
  }) =>
      TaskCategory(
        id: id,
        name: name ?? this.name,
        colorHex: colorHex ?? this.colorHex,
        icon: icon ?? this.icon,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorHex': colorHex,
        'icon': icon,
      };

  factory TaskCategory.fromJson(Map<String, dynamic> j) => TaskCategory(
        id: j['id'] ?? j['name'],
        name: j['name'],
        colorHex: j['colorHex'] ?? '6C5ECF',
        icon: j['icon'] ?? '📌',
      );

  static List<TaskCategory> get defaults => [
        const TaskCategory(id: 'work',     name: 'Trabalho', colorHex: '185FA5', icon: '💼'),
        const TaskCategory(id: 'personal', name: 'Pessoal',  colorHex: '3B6D11', icon: '🙂'),
        const TaskCategory(id: 'health',   name: 'Saúde',    colorHex: '854F0B', icon: '🏃'),
      ];

  static List<TaskCategory> listFromJson(String src) {
    final list = json.decode(src) as List;
    return list.map((e) => TaskCategory.fromJson(e)).toList();
  }

  static String listToJson(List<TaskCategory> cats) =>
      json.encode(cats.map((e) => e.toJson()).toList());
}
