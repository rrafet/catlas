import 'dart:async';

import 'package:catlas/models/app_user.dart';
import 'package:catlas/models/cat.dart';
import 'package:catlas/models/refill.dart';
import 'package:catlas/models/report.dart';
import 'package:catlas/models/sighting.dart';
import 'package:catlas/models/station.dart';
import 'package:catlas/services/auth_service.dart';
import 'package:catlas/services/cat_service.dart';
import 'package:catlas/services/report_service.dart';
import 'package:catlas/services/sighting_service.dart';
import 'package:catlas/services/station_service.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({this.user});

  AppUser? user;

  @override
  Future<AppUser?> currentUser() async => user;

  @override
  Future<AppUser> signIn(String email, String password) async {
    final signedIn = AppUser(
      uid: 'user-1',
      email: email,
      displayName: '',
      role: 'member',
    );
    user = signedIn;
    return signedIn;
  }

  @override
  Future<AppUser> signUp(
    String displayName,
    String email,
    String password,
  ) async {
    final signedUp = AppUser(
      uid: 'user-1',
      email: email,
      displayName: displayName,
      role: 'member',
    );
    user = signedUp;
    return signedUp;
  }

  @override
  Future<void> signOut() async {
    user = null;
  }
}

class FakeCatService implements CatService {
  FakeCatService({List<Cat>? cats}) : cats = cats ?? [];

  List<Cat> cats;
  final _changes = StreamController<List<Cat>>.broadcast();

  @override
  Stream<List<Cat>> watchCats() async* {
    yield cats;
    yield* _changes.stream;
  }

  @override
  Future<void> addCat(Cat cat) async {
    cats = [...cats, cat];
    _changes.add(cats);
  }

  @override
  Future<void> updateCat(Cat cat) async {
    cats = cats.map((other) => other.id == cat.id ? cat : other).toList();
    _changes.add(cats);
  }

  @override
  Future<void> deleteCat(String id) async {
    cats = cats.where((cat) => cat.id != id).toList();
    _changes.add(cats);
  }
}

class FakeSightingService implements SightingService {
  List<Sighting> sightings = [];
  final _changes = StreamController<List<Sighting>>.broadcast();

  @override
  Stream<List<Sighting>> watchSightings(String catId) async* {
    yield sightings.where((sighting) => sighting.catId == catId).toList();
    yield* _changes.stream.map(
      (all) => all.where((sighting) => sighting.catId == catId).toList(),
    );
  }

  @override
  Future<void> addSighting(Sighting sighting) async {
    sightings = [...sightings, sighting];
    _changes.add(sightings);
  }
}

class FakeReportService implements ReportService {
  FakeReportService({List<Report>? reports}) : reports = reports ?? [];

  List<Report> reports;
  final _changes = StreamController<List<Report>>.broadcast();

  @override
  Stream<List<Report>> watchOpenReports() async* {
    yield reports;
    yield* _changes.stream;
  }

  @override
  Future<void> addReport(Report report) async {
    reports = [...reports, report];
    _changes.add(reports);
  }

  @override
  Future<void> resolveReport(String id, String resolvedBy) async {
    reports = reports.where((report) => report.id != id).toList();
    _changes.add(reports);
  }
}

class FakeStationService implements StationService {
  FakeStationService({List<Station>? stations}) : stations = stations ?? [];

  List<Station> stations;
  Map<String, List<Refill>> refills = {};
  final _changes = StreamController<List<Station>>.broadcast();
  final _refillChanges = StreamController<String>.broadcast();

  @override
  Stream<List<Station>> watchStations() async* {
    yield stations;
    yield* _changes.stream;
  }

  @override
  Stream<List<Refill>> watchRefills(String stationId) async* {
    yield refills[stationId] ?? [];
    yield* _refillChanges.stream
        .where((id) => id == stationId)
        .map((id) => refills[id]!);
  }

  @override
  Future<void> logRefill(String stationId, Refill refill) async {
    final station = stations.firstWhere((station) => station.id == stationId);
    if (refill.type != 'water') {
      station.lastFoodAt = refill.createdAt;
      station.lastFoodBy = refill.byName;
    }
    if (refill.type != 'food') {
      station.lastWaterAt = refill.createdAt;
      station.lastWaterBy = refill.byName;
    }
    refills[stationId] = [refill, ...?refills[stationId]];
    _changes.add(stations);
    _refillChanges.add(stationId);
  }
}
