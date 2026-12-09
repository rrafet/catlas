import 'package:cloud_firestore/cloud_firestore.dart';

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
}
