import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/cat.dart';
import '../models/sighting.dart';
import '../services/cat_service.dart';
import '../services/sighting_service.dart';

class CatProvider extends ChangeNotifier {
  CatProvider({CatService? service, SightingService? sightingService})
    : _service = service ?? CatService(),
      _sightingService = sightingService ?? SightingService() {
    _subscription = _service.watchCats().listen(
      (cats) {
        _cats = cats;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object error) {
        _isLoading = false;
        _error = 'Could not load cats. Check your connection and try again.';
        notifyListeners();
      },
    );
  }

  final CatService _service;
  final SightingService _sightingService;
  late final StreamSubscription<List<Cat>> _subscription;

  List<Cat> _cats = [];
  bool _isLoading = true;
  String? _error;

  List<Cat> get cats => _cats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Stream<List<Sighting>> watchSightings(String catId) =>
      _sightingService.watchSightings(catId);

  Future<void> addCat(Cat cat) => _service.addCat(cat);

  Future<void> updateCat(Cat cat) => _service.updateCat(cat);

  Future<void> deleteCat(Cat cat) async {
    // Removed locally first so a swiped card leaves the list right away.
    _cats = _cats.where((other) => other.id != cat.id).toList();
    notifyListeners();
    await _service.deleteCat(cat.id);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
