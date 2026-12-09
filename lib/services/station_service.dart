import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/refill.dart';
import '../models/station.dart';

class StationService {
  final CollectionReference<Map<String, dynamic>> _stations = FirebaseFirestore
      .instance
      .collection('stations');

  Stream<List<Station>> watchStations() {
    return _stations
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Station.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<Refill>> watchRefills(String stationId) {
    return _stations
        .doc(stationId)
        .collection('refills')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Refill.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // only the picked timer is updated, the other one stays the same
  Future<void> logRefill(String stationId, Refill refill) async {
    final station = _stations.doc(stationId);
    final time = Timestamp.fromDate(refill.createdAt);
    final changes = <String, dynamic>{};
    if (refill.type != 'water') {
      changes['lastFoodAt'] = time;
      changes['lastFoodBy'] = refill.byName;
    }
    if (refill.type != 'food') {
      changes['lastWaterAt'] = time;
      changes['lastWaterBy'] = refill.byName;
    }

    final batch = FirebaseFirestore.instance.batch();
    batch.update(station, changes);
    batch.set(station.collection('refills').doc(), refill.toMap());
    await batch.commit();
  }
}
