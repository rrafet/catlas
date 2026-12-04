import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? dateFromFirestore(Object? value) {
  if (value is Timestamp) return value.toDate();
  return null;
}

Timestamp? dateToFirestore(DateTime? date) {
  if (date == null) return null;
  return Timestamp.fromDate(date);
}

Offset? offsetFromFirestore(Object? value) {
  if (value is! Map) return null;
  final x = value['x'];
  final y = value['y'];
  if (x is! num || y is! num) return null;
  return Offset(x.toDouble(), y.toDouble());
}

Map<String, double>? offsetToFirestore(Offset? offset) {
  if (offset == null) return null;
  return {'x': offset.dx, 'y': offset.dy};
}
