import 'firestore_convert.dart';

class Refill {
  const Refill({
    required this.id,
    required this.type,
    required this.byUid,
    required this.byName,
    required this.createdAt,
  });

  final String id;
  // food, water or both
  final String type;
  final String byUid;
  final String byName;
  final DateTime createdAt;

  String get typeText {
    if (type == 'both') return 'Food and water';
    if (type == 'water') return 'Water';
    return 'Food';
  }

  factory Refill.fromMap(String id, Map<String, dynamic> map) {
    return Refill(
      id: id,
      type: map['type'] as String? ?? 'food',
      byUid: map['byUid'] as String? ?? '',
      byName: map['byName'] as String? ?? '',
      createdAt: dateFromFirestore(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'byUid': byUid,
      'byName': byName,
      'createdAt': dateToFirestore(createdAt),
    };
  }
}
