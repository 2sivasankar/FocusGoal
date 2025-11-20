class FlashcardModel {
  final String id;
  final String front;
  final String back;

  FlashcardModel({required this.id, required this.front, required this.back});

  /// Create model from Firestore document
  factory FlashcardModel.fromMap(String id, Map<String, dynamic>? map) {
    map ??= {}; // prevent null crashes

    return FlashcardModel(
      id: id,
      front: map['front'] ?? '',
      back: map['back'] ?? '',
    );
  }

  /// Convert model to Firestore map
  Map<String, dynamic> toMap() {
    return {'front': front, 'back': back};
  }

  @override
  String toString() {
    return 'FlashcardModel(id: $id, front: $front, back: $back)';
  }
}
