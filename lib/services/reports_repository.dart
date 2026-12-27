import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/report_item.dart';

/// Data access contract for lost/found reports.
///
/// Having the screen depend on this interface keeps the UI independent from
/// Firestore and lets tests use an in-memory implementation.
abstract class ReportsRepository {
  /// Watches the signed-in user's reports from both collections.
  Stream<List<ReportItem>> watchReports();

  /// Watches all reports (both collections) for dashboard/home stats.
  Stream<List<ReportItem>> watchAllReports();

  /// Creates a lost or found report.
  ///
  /// [type] must be `lost` or `found`. [data] contains the report fields
  /// collected by the report wizard.
  Future<void> createReport({
    required String type,
    required Map<String, dynamic> data,
  });

  /// Updates an existing report in place.
  Future<void> updateReport(ReportItem report);

  /// Permanently deletes an existing report.
  Future<void> deleteReport(ReportItem report);
}

/// Firestore-backed implementation.
///
/// All operations are scoped to the signed-in user through the `userId` field
/// written when a report is created.
class FirestoreReportsRepository implements ReportsRepository {
  static const _lostCollection = 'lost_items';
  static const _foundCollection = 'found_items';

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  String? _currentUserId() {
    if (!_firebaseReady) return null;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  String? _currentUserEmail() {
    if (!_firebaseReady) return null;
    try {
      return FirebaseAuth.instance.currentUser?.email;
    } catch (_) {
      return null;
    }
  }

  String _collectionForType(String type) {
    return type.trim().toLowerCase() == 'found'
        ? _foundCollection
        : _lostCollection;
  }

  @override
  Stream<List<ReportItem>> watchReports() {
    if (!_firebaseReady) {
      // Keeps the screen usable in environments where Firebase has not been
      // initialised (for example widget tests).
      return Stream<List<ReportItem>>.value(const <ReportItem>[]);
    }

    final userId = _currentUserId();
    if (userId == null) {
      return Stream<List<ReportItem>>.value(const <ReportItem>[]);
    }

    return _watchCombined(
      lostQuery: FirebaseFirestore.instance
          .collection(_lostCollection)
          .where('userId', isEqualTo: userId),
      foundQuery: FirebaseFirestore.instance
          .collection(_foundCollection)
          .where('userId', isEqualTo: userId),
    );
  }

  @override
  Stream<List<ReportItem>> watchAllReports() {
    if (!_firebaseReady) {
      return Stream<List<ReportItem>>.value(const <ReportItem>[]);
    }
    return _watchCombined(
      lostQuery: FirebaseFirestore.instance.collection(_lostCollection),
      foundQuery: FirebaseFirestore.instance.collection(_foundCollection),
    );
  }

  Stream<List<ReportItem>> _watchCombined({
    required Query<Map<String, dynamic>> lostQuery,
    required Query<Map<String, dynamic>> foundQuery,
  }) {
    final controller = StreamController<List<ReportItem>>();
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? lostSubscription;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? foundSubscription;

    var lostReports = <ReportItem>[];
    var foundReports = <ReportItem>[];

    void emit() {
      if (controller.isClosed) return;
      final combined = <ReportItem>[...lostReports, ...foundReports]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      controller.add(combined);
    }

    void listenTo(Query<Map<String, dynamic>> query, bool isFound) {
      final subscription = query.snapshots().listen(
        (snapshot) {
          final reports = snapshot.docs
              .map((doc) => ReportItem.fromFirestore(doc.id, doc.data()))
              .toList();
          if (isFound) {
            foundReports = reports;
          } else {
            lostReports = reports;
          }
          emit();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        },
      );

      if (isFound) {
        foundSubscription = subscription;
      } else {
        lostSubscription = subscription;
      }
    }

    controller.onListen = () {
      listenTo(lostQuery, false);
      listenTo(foundQuery, true);
    };
    controller.onCancel = () async {
      await lostSubscription?.cancel();
      await foundSubscription?.cancel();
    };

    return controller.stream;
  }

  @override
  Future<void> createReport({
    required String type,
    required Map<String, dynamic> data,
  }) async {
    final normalizedType = type.trim().toLowerCase() == 'found'
        ? 'found'
        : 'lost';
    if (!_firebaseReady) return;
    final firestore = _firestore();
    final status =
        (data['status'] ?? (normalizedType == 'found' ? 'reported' : 'open'))
            .toString()
            .trim()
            .toLowerCase();

    await firestore.collection(_collectionForType(normalizedType)).add({
      ...data,
      'type': normalizedType,
      'status': status,
      'userId': _currentUserId(),
      'userEmail': _currentUserEmail(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateReport(ReportItem report) async {
    if (!_firebaseReady) return;
    final firestore = _firestore();
    await firestore
        .collection(_collectionForType(report.type))
        .doc(report.id)
        .update({
          'itemName': report.itemName,
          'category': report.category,
          'color': report.color,
          'brand': report.brand,
          'status': report.status.trim().toLowerCase(),
          'imageUrl': report.imageUrl.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
          if (report.isLost) ...{
            'uniqueIdentifiers': report.description,
            'lastSeenLocation': report.location,
            'lastSeenDate': report.date,
            'lastSeenTime': report.time,
            'offerReward': report.offerReward,
          } else ...{
            'description': report.description,
            'locationFound': report.location,
            'dateFound': report.date,
            'timeFound': report.time,
            'secretDetail': report.secretDetail,
            'handoverOption': report.handoverOption,
          },
        });
  }

  @override
  Future<void> deleteReport(ReportItem report) async {
    if (!_firebaseReady) return;
    final firestore = _firestore();
    await firestore
        .collection(_collectionForType(report.type))
        .doc(report.id)
        .delete();
  }

  FirebaseFirestore _firestore() {
    if (!_firebaseReady) {
      throw StateError(
        'The report store is unavailable because Firebase is not initialised.',
      );
    }
    return FirebaseFirestore.instance;
  }
}
