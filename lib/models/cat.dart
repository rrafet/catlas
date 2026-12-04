import 'dart:ui';

import 'firestore_convert.dart';

class Cat {
  Cat({
    required this.id,
    required this.name,
    required this.zone,
    required this.coat,
    required this.description,
    required this.tags,
    required this.photoUrl,
    required this.lastSeenAt,
    required this.lastSeenPlace,
    required this.mapPosition,
  });

  final String id;
  String name;
  String zone;
  String coat;
  String description;
  List<String> tags;
  String photoUrl;
  DateTime? lastSeenAt;
  String? lastSeenPlace;
  Offset? mapPosition;

  String get seenText {
    final time = lastSeenAt;
    if (time == null) return 'Not seen yet';
    return 'Seen ${timeAgo(time)}';
  }

  factory Cat.fromMap(String id, Map<String, dynamic> map) {
    final tags = map['tags'];
    return Cat(
      id: id,
      name: map['name'] as String? ?? '',
      zone: map['zone'] as String? ?? '',
      coat: map['coat'] as String? ?? '',
      description: map['description'] as String? ?? '',
      tags: tags is List ? tags.whereType<String>().toList() : [],
      photoUrl: map['photoUrl'] as String? ?? '',
      lastSeenAt: dateFromFirestore(map['lastSeenAt']),
      lastSeenPlace: map['lastSeenPlace'] as String?,
      mapPosition: offsetFromFirestore(map['mapPosition']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'zone': zone,
      'coat': coat,
      'description': description,
      'tags': tags,
      'photoUrl': photoUrl,
      'lastSeenAt': dateToFirestore(lastSeenAt),
      'lastSeenPlace': lastSeenPlace,
      'mapPosition': offsetToFirestore(mapPosition),
    };
  }
}

String timeAgo(DateTime time) {
  final difference = DateTime.now().difference(time);
  if (difference.inMinutes < 1) return 'just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
  if (difference.inHours < 24) return '${difference.inHours} h ago';
  if (difference.inDays < 2) return 'yesterday';
  return '${difference.inDays} days ago';
}
