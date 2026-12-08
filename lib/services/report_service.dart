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

  Future<void> addReport(Report report) async {
    await _reports.add(report.toMap());
  }

  // Marks a report as resolved. It then drops out of watchOpenReports.
  Future<void> resolveReport(String id, String resolvedBy) async {
    await _reports.doc(id).update({
      'status': 'resolved',
      'resolvedAt': FieldValue.serverTimestamp(),
      'resolvedBy': resolvedBy,
    });
  }
}
