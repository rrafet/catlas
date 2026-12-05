import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cat.dart';

class CatService {
  final CollectionReference<Map<String, dynamic>> _cats = FirebaseFirestore
      .instance
      .collection('cats');

  Stream<List<Cat>> watchCats() {
    return _cats
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Cat.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> addCat(Cat cat) async {
    await _cats.add(cat.toMap());
  }

  Future<void> updateCat(Cat cat) async {
    await _cats.doc(cat.id).set(cat.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteCat(String id) async {
    await _cats.doc(id).delete();
  }
}
