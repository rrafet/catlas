import 'dart:ui';

import '../models/cat.dart';
import '../models/report.dart';
import '../models/station.dart';

const String joinCode = 'SUCATS';
const String orgName = 'Sabancı University';

const Map<String, Offset> campusSpots = {
  'UC': Offset(0.65, 0.18),
  'FMAN': Offset(0.22, 0.34),
  'FENS': Offset(0.92, 0.38),
  'Campus Centre': Offset(0.47, 0.50),
  'FASS': Offset(0.91, 0.72),
  'SL': Offset(0.06, 0.82),
};

const List<String> catZones = ['FENS', 'FASS', 'Library', 'Dorms'];

const List<String> catColours = [
  'Tabby',
  'Ginger',
  'Black',
  'White',
  'Calico',
  'Grey',
];

final DateTime _now = DateTime.now();

final List<Cat> placeholderCats = [
  Cat(
    id: 'SU-001',
    name: 'Balım',
    zone: 'Library',
    coat: 'White',
    description: 'White with black patches. Likes napping on the grass.',
    tags: [],
    photoUrl: 'assets/images/cats/SU-001.jpg',
    lastSeenAt: _now.subtract(const Duration(minutes: 40)),
    lastSeenPlace: 'Library',
    mapPosition: const Offset(0.20, 0.55),
  ),
  Cat(
    id: 'SU-002',
    name: 'Ebru',
    zone: 'FENS',
    coat: 'Ginger',
    description: 'Sweet but a bit shy around crowds.',
    tags: [],
    photoUrl: 'assets/images/cats/SU-002.jpg',
    lastSeenAt: _now.subtract(const Duration(hours: 2)),
    lastSeenPlace: 'FENS',
    mapPosition: const Offset(0.88, 0.45),
  ),
  Cat(
    id: 'SU-003',
    name: 'Hero',
    zone: 'FASS',
    coat: 'Ginger',
    description: 'Very calm, usually stretched out on a warm radiator.',
    tags: [],
    photoUrl: 'assets/images/cats/SU-003.jpg',
    lastSeenAt: _now.subtract(const Duration(hours: 3)),
    lastSeenPlace: 'FASS',
    mapPosition: const Offset(0.85, 0.80),
  ),
  Cat(
    id: 'SU-004',
    name: 'Zeytin',
    zone: 'Dorms',
    coat: 'White',
    description: 'White with ginger patches. Curious and always on the move.',
    tags: [],
    photoUrl: 'assets/images/cats/SU-004.jpg',
    lastSeenAt: _now.subtract(const Duration(hours: 5)),
    lastSeenPlace: 'Dorms',
    mapPosition: const Offset(0.40, 0.30),
  ),
  Cat(
    id: 'SU-005',
    name: 'Köpük',
    zone: 'Dorms',
    coat: 'Tabby',
    description: 'Playful young tabby with a white chest.',
    tags: [],
    photoUrl: 'assets/images/cats/SU-005.jpg',
    lastSeenAt: _now.subtract(const Duration(hours: 8)),
    lastSeenPlace: 'Dorms',
    mapPosition: const Offset(0.15, 0.90),
  ),
  Cat(
    id: 'SU-006',
    name: 'Pamuk',
    zone: 'Library',
    coat: 'Ginger',
    description: 'Ginger and white. Friendly and easy to approach.',
    tags: [],
    photoUrl: 'https://raw.githubusercontent.com/rrafet/catlas/main/docs/images/SU-006.jpg',
    lastSeenAt: _now.subtract(const Duration(hours: 26)),
    lastSeenPlace: 'Library',
    mapPosition: const Offset(0.30, 0.70),
  ),
];

final List<Station> placeholderStations = [
  Station(
    id: 'ST-001',
    name: 'A6 Entrance',
    area: 'Dorms',
    mapPosition: const Offset(0.12, 0.76),
    lastFoodAt: _now.subtract(const Duration(hours: 22)),
    lastFoodBy: 'Ecem',
    lastWaterAt: _now.subtract(const Duration(hours: 9)),
    lastWaterBy: 'Cansu',
  ),
  Station(
    id: 'ST-002',
    name: 'FASS Steps',
    area: 'FASS',
    mapPosition: const Offset(0.86, 0.66),
    lastFoodAt: _now.subtract(const Duration(hours: 18)),
    lastFoodBy: 'Ecem',
    lastWaterAt: _now.subtract(const Duration(hours: 20)),
    lastWaterBy: 'Cansu',
  ),
  Station(
    id: 'ST-003',
    name: 'FENS Entrance',
    area: 'FENS',
    mapPosition: const Offset(0.78, 0.42),
    lastFoodAt: _now.subtract(const Duration(hours: 14)),
    lastFoodBy: 'Ecem',
    lastWaterAt: _now.subtract(const Duration(hours: 6)),
    lastWaterBy: 'Cansu',
  ),
  Station(
    id: 'ST-004',
    name: 'Dorm A Courtyard',
    area: 'Dorms',
    mapPosition: const Offset(0.30, 0.88),
    lastFoodAt: _now.subtract(const Duration(hours: 7)),
    lastFoodBy: 'Ecem',
    lastWaterAt: _now.subtract(const Duration(hours: 3)),
    lastWaterBy: 'Cansu',
  ),
  Station(
    id: 'ST-005',
    name: 'University Center Entrance',
    area: 'UC',
    mapPosition: const Offset(0.55, 0.25),
    lastFoodAt: _now,
    lastFoodBy: 'Ecem',
    lastWaterAt: _now,
    lastWaterBy: 'Cansu',
  ),
];

final List<Report> placeholderReports = [
  Report(
    id: 'RP-001',
    catId: 'SU-002',
    catName: 'Ebru',
    summary: 'Limping',
    description: 'Limping a little on her front left leg, still eating fine.',
    place: 'A6',
    photoUrl: 'assets/images/cats/SU-002.jpg',
    status: 'open',
    authorUid: '',
    createdAt: _now.subtract(const Duration(hours: 3)),
    resolvedAt: null,
    resolvedBy: null,
  ),
  Report(
    id: 'RP-002',
    catId: null,
    catName: null,
    summary: 'Eye infection',
    description: 'Grey tabby with a watery eye, seems a bit weak.',
    place: 'Dorm A Courtyard',
    photoUrl: 'assets/images/cats/SU-007.jpg',
    status: 'open',
    authorUid: '',
    createdAt: _now.subtract(const Duration(hours: 26)),
    resolvedAt: null,
    resolvedBy: null,
  ),
];
