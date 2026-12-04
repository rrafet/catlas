import 'dart:ui';

import 'firestore_convert.dart';

class Sighting {
  const Sighting({
    required this.id,
    required this.catId,
    required this.place,
    required this.mapPosition,
    required this.seenAt,
    required this.byUid,
    required this.createdAt,
  });

  final String id;
  final String? catId;
  final String place;
  final Offset? mapPosition;
  final DateTime seenAt;
  final String byUid;
  final DateTime createdAt;

  factory Sighting.fromMap(String id, Map<String, dynamic> map) {
    final createdAt = dateFromFirestore(map['createdAt']) ?? DateTime.now();
    return Sighting(
      id: id,
      catId: map['catId'] as String?,
      place: map['place'] as String? ?? '',
      mapPosition: offsetFromFirestore(map['mapPosition']),
      seenAt: dateFromFirestore(map['seenAt']) ?? createdAt,
      byUid: map['byUid'] as String? ?? '',
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'catId': catId,
      'place': place,
      'mapPosition': offsetToFirestore(mapPosition),
      'seenAt': dateToFirestore(seenAt),
      'byUid': byUid,
      'createdAt': dateToFirestore(createdAt),
    };
  }
}
