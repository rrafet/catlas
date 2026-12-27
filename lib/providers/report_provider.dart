import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/report.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider({ReportService? service})
    : _service = service ?? ReportService() {
    _subscription = _service.watchOpenReports().listen(
      (reports) {
        _reports = reports;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = 'Could not load reports. Check your connection and try again.';
        notifyListeners();
      },
    );
  }

  final ReportService _service;
  late final StreamSubscription<List<Report>> _subscription;

  List<Report> _reports = [];
  bool _isLoading = true;
  String? _error;

  // Open reports only, newest first.
  List<Report> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> addReport(Report report) => _service.addReport(report);

  Future<void> resolveReport(Report report, String resolvedBy) =>
      _service.resolveReport(report.id, resolvedBy);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
