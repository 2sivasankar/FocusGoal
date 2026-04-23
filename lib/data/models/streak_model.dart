class StreakModel {
  final String id;
  final String title;
  final String description;
  final Map<String, dynamic>
  days; // { "yyyy-MM-dd": { rating: int, updatedAt: timestamp } }

  StreakModel({
    required this.id,
    required this.title,
    required this.description,
    required this.days,
  });

  factory StreakModel.fromMap(Map<String, dynamic> map, String id) {
    return StreakModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      days: (map['days'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'description': description, 'days': days};
  }
}
