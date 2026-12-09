import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/station.dart';
import '../services/station_service.dart';

class StationProvider extends ChangeNotifier {
  StationProvider() {
    _subscription = _service.watchStations().listen(
      (stations) {
        _stations = stations;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error =
            'Could not load stations. Check your connection and try again.';
        notifyListeners();
      },
    );
  }

  final StationService _service = StationService();
  late final StreamSubscription<List<Station>> _subscription;

  List<Station> _stations = [];
  bool _isLoading = true;
  String? _error;

  List<Station> get stations => _stations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // used by station detail so it gets the live version of the station
  Station? stationById(String id) {
    for (final station in _stations) {
      if (station.id == id) return station;
    }
    return null;
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
