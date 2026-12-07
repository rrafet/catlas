import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report.dart';

class ReportService {
  final CollectionReference<Map<String, dynamic>> _reports = FirebaseFirestore
      .instance
      .collection('reports');

  // Only open reports, newest first. Sorted here instead of with orderBy,
  // so Firestore does not need an extra index for status + createdAt.
  Stream<List<Report>> watchOpenReports() {
    return _reports
        .where('status', isEqualTo: 'open')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => Report.fromMap(doc.id, doc.data()))
                  .toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        );
  }
}
