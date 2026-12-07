import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/body_measurement.dart';
import '../models/routine.dart';
import '../models/workout_session.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _routines =>
      _db.collection('routines');

  CollectionReference<Map<String, dynamic>> get _sessions =>
      _db.collection('workout_sessions');

  CollectionReference<Map<String, dynamic>> get _measurements =>
      _db.collection('body_measurements');

  Stream<List<Routine>> watchRoutines(String userId) {
    return _routines
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Routine.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<List<Routine>> getRoutines(String userId) async {
    final snapshot = await _routines
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Routine.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<String> createRoutine(Routine routine) async {
    final doc = await _routines.add(routine.toMap());
    return doc.id;
  }

  Future<Routine?> getRoutine(String id) async {
    final doc = await _routines.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return Routine.fromMap(doc.id, doc.data()!);
  }

  Future<void> deleteRoutine(String id) => _routines.doc(id).delete();

  Future<String> createSession(WorkoutSession session) async {
    final doc = await _sessions.add(session.toMap());
    return doc.id;
  }

  Stream<List<WorkoutSession>> watchSessions(String userId, {int limit = 10}) {
    return _sessions
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WorkoutSession.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<WorkoutSession?> getLatestSession(String userId) async {
    final snapshot = await _sessions
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return WorkoutSession.fromMap(doc.id, doc.data());
  }

  Future<String> createMeasurement(BodyMeasurement measurement) async {
    final doc = await _measurements.add(measurement.toMap());
    return doc.id;
  }

  Stream<List<BodyMeasurement>> watchMeasurements(
    String userId, {
    int limit = 20,
  }) {
    return _measurements
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BodyMeasurement.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<BodyMeasurement?> getLatestMeasurement(String userId) async {
    final snapshot = await _measurements
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return BodyMeasurement.fromMap(doc.id, doc.data());
  }
}
