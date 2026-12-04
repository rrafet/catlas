import 'firestore_convert.dart';

class Report {
  const Report({
    required this.id,
    required this.catId,
    required this.catName,
    required this.summary,
    required this.description,
    required this.place,
    required this.photoUrl,
    required this.status,
    required this.authorUid,
    required this.createdAt,
    required this.resolvedAt,
    required this.resolvedBy,
  });

  final String id;
  final String? catId;
  final String? catName;
  final String summary;
  final String description;
  final String place;
  final String photoUrl;
  final String status;
  final String authorUid;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? resolvedBy;

  bool get isResolved => status == 'resolved';

  factory Report.fromMap(String id, Map<String, dynamic> map) {
    return Report(
      id: id,
      catId: map['catId'] as String?,
      catName: map['catName'] as String?,
      summary: map['summary'] as String? ?? '',
      description: map['description'] as String? ?? '',
      place: map['place'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      status: map['status'] == 'resolved' ? 'resolved' : 'open',
      authorUid: map['authorUid'] as String? ?? '',
      createdAt: dateFromFirestore(map['createdAt']) ?? DateTime.now(),
      resolvedAt: dateFromFirestore(map['resolvedAt']),
      resolvedBy: map['resolvedBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'catId': catId,
      'catName': catName,
      'summary': summary,
      'description': description,
      'place': place,
      'photoUrl': photoUrl,
      'status': status,
      'authorUid': authorUid,
      'createdAt': dateToFirestore(createdAt),
      'resolvedAt': dateToFirestore(resolvedAt),
      'resolvedBy': resolvedBy,
    };
  }
}
