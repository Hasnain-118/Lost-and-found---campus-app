import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/campus_item.dart';

/// Data access contract for public campus feeds shown on the Home screen.
abstract class CampusFeedRepository {
  Stream<List<CampusItem>> watchRecentFoundItems({int limit = 4});

  Stream<List<CampusItem>> watchRecentLostItems({int limit = 1});
}

/// Firestore-backed implementation for `found_items` and `lost_items`.
class FirestoreCampusFeedRepository implements CampusFeedRepository {
  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  @override
  Stream<List<CampusItem>> watchRecentFoundItems({int limit = 4}) {
    return _watch(
      collection: 'found_items',
      limit: limit,
      fromDocument: CampusItem.fromFoundDocument,
    );
  }

  @override
  Stream<List<CampusItem>> watchRecentLostItems({int limit = 1}) {
    return _watch(
      collection: 'lost_items',
      limit: limit,
      fromDocument: CampusItem.fromLostDocument,
    );
  }

  Stream<List<CampusItem>> _watch({
    required String collection,
    required int limit,
    required CampusItem Function(String, Map<String, dynamic>) fromDocument,
  }) {
    if (!_firebaseReady) {
      return Stream<List<CampusItem>>.value(const <CampusItem>[]);
    }

    return FirebaseFirestore.instance
        .collection(collection)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => fromDocument(
                  doc.id,
                  CampusItem.fromSnapshotData(doc.data()),
                ),
              )
              .toList(),
        );
  }
}
