import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/firestore_convert.dart';
import '../models/sighting.dart';

class SightingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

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
