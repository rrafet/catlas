import 'dart:ui';

import 'cat.dart';
import 'firestore_convert.dart';

class Station {
  Station({
    required this.id,
    required this.name,
    required this.area,
    required this.mapPosition,
    required this.lastFoodAt,
    required this.lastFoodBy,
    required this.lastWaterAt,
    required this.lastWaterBy,
  });

  final String id;
  final String name;
  final String area;
  final Offset mapPosition;
  DateTime? lastFoodAt;
  String? lastFoodBy;
  DateTime? lastWaterAt;
  String? lastWaterBy;

  int get foodHours => _hoursSince(lastFoodAt);
  int get waterHours => _hoursSince(lastWaterAt);
  String get foodBy => _byText(lastFoodBy, lastFoodAt);
  String get waterBy => _byText(lastWaterBy, lastWaterAt);

  factory Station.fromMap(String id, Map<String, dynamic> map) {
    return Station(
      id: id,
      name: map['name'] as String? ?? '',
      area: map['area'] as String? ?? '',
      mapPosition: offsetFromFirestore(map['mapPosition']) ?? Offset.zero,
      lastFoodAt: dateFromFirestore(map['lastFoodAt']),
      lastFoodBy: map['lastFoodBy'] as String?,
      lastWaterAt: dateFromFirestore(map['lastWaterAt']),
      lastWaterBy: map['lastWaterBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'area': area,
      'mapPosition': offsetToFirestore(mapPosition),
      'lastFoodAt': dateToFirestore(lastFoodAt),
      'lastFoodBy': lastFoodBy,
      'lastWaterAt': dateToFirestore(lastWaterAt),
      'lastWaterBy': lastWaterBy,
    };
  }
}

int _hoursSince(DateTime? time) {
  if (time == null) return 0;
  return DateTime.now().difference(time).inHours;
}

String _byText(String? by, DateTime? time) {
  if (by == null || time == null) return '';
  return '$by · ${timeAgo(time)}';
}
