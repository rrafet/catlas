import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/sighting.dart';

class SightingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addSighting(Sighting sighting) async {
    await _db.collection('sightings').add(sighting.toMap());
  }
}
