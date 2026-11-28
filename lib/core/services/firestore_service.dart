import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../features/auth/domain/models/user_model.dart';

/// Cloud backup of the user profile and a short daily step history.
///
/// Layout:
///   users/{userId}                     -> profile fields
///   users/{userId}/daily_steps/{yyyy-mm-dd} -> { steps, goal, updatedAt }
///
/// Local storage (Hive) stays the source of truth. Every call here is
/// best-effort: if Firebase isn't set up, or the device is offline, it logs
/// and returns without affecting the app.
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  /// Minimum gap between writes for the same day, so the step sensor
  /// doesn't turn into a write per step.
  static const Duration _stepWriteGap = Duration(seconds: 60);

  final Map<String, int> _lastSteps = {};
  final Map<String, DateTime> _lastWrite = {};

  bool get _ready => Firebase.apps.isNotEmpty;

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      FirebaseFirestore.instance.collection('users').doc(userId);

  /// Creates or updates the profile document for [user].
  Future<void> saveProfile(UserModel user) async {
    if (!_ready) return;
    try {
      await _userDoc(user.id).set({
        ...user.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('FirestoreService: saveProfile failed ($e)');
    }
  }

  /// Fetches the stored profile, or null if none / unavailable.
  Future<UserModel?> loadProfile(String userId) async {
    if (!_ready) return null;
    try {
      final snap = await _userDoc(userId).get();
      final data = snap.data();
      return data == null ? null : UserModel.fromJson(data);
    } catch (e) {
      debugPrint('FirestoreService: loadProfile failed ($e)');
      return null;
    }
  }

  /// Saves one day's step total. Skips unchanged values and throttles
  /// frequent updates; [force] bypasses the throttle.
  Future<void> saveDailySteps({
    required String userId,
    required String day,
    required int steps,
    int? goal,
    bool force = false,
  }) async {
    if (!_ready) return;
    final key = '$userId/$day';
    if (_lastSteps[key] == steps) return;
    final last = _lastWrite[key];
    final now = DateTime.now();
    if (!force && last != null && now.difference(last) < _stepWriteGap) return;

    _lastSteps[key] = steps;
    _lastWrite[key] = now;
    try {
      await _userDoc(userId).collection('daily_steps').doc(day).set({
        'day': day,
        'steps': steps,
        'goal': ?goal,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      // Let the next call retry.
      _lastSteps.remove(key);
      _lastWrite.remove(key);
      debugPrint('FirestoreService: saveDailySteps failed ($e)');
    }
  }

  /// Most recent [days] daily totals as {yyyy-mm-dd: steps}.
  Future<Map<String, int>> loadRecentSteps(
    String userId, {
    int days = 30,
  }) async {
    if (!_ready) return {};
    try {
      final snap = await _userDoc(userId)
          .collection('daily_steps')
          .orderBy('day', descending: true)
          .limit(days)
          .get();
      return {
        for (final d in snap.docs)
          d.id: (d.data()['steps'] as num?)?.toInt() ?? 0,
      };
    } catch (e) {
      debugPrint('FirestoreService: loadRecentSteps failed ($e)');
      return {};
    }
  }
}
