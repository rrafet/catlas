import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/firestore_convert.dart';
import '../models/sighting.dart';

class SightingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // sorted here instead of orderBy so firestore doesn't need a composite index
  Stream<List<Sighting>> watchSightings(String catId) {
    return _db
        .collection('sightings')
        .where('catId', isEqualTo: catId)
        .snapshots()
        .map((snapshot) {
          final sightings = snapshot.docs
              .map((doc) => Sighting.fromMap(doc.id, doc.data()))
              .toList();
          sightings.sort((a, b) => b.seenAt.compareTo(a.seenAt));
          return sightings.take(10).toList();
        });
  }

  Future<void> addSighting(Sighting sighting) async {
    final sightingRef = _db.collection('sightings').doc();
    final catId = sighting.catId;

    await _db.runTransaction((transaction) async {
      if (catId != null) {
        final catRef = _db.collection('cats').doc(catId);
        final catDoc = await transaction.get(catRef);
        final lastSeenAt = dateFromFirestore(catDoc.data()?['lastSeenAt']);
        // an older sighting should not replace a newer one
        if (catDoc.exists &&
            (lastSeenAt == null || sighting.seenAt.isAfter(lastSeenAt))) {
          transaction.update(catRef, {
            'lastSeenAt': dateToFirestore(sighting.seenAt),
            'lastSeenPlace': sighting.place,
            'mapPosition': offsetToFirestore(sighting.mapPosition),
          });
        }
      }
      transaction.set(sightingRef, sighting.toMap());
    });
  }
}
