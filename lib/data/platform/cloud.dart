import 'package:google_sign_in/google_sign_in.dart';

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/data/platform/validation.dart';

const configured = bool.fromEnvironment('FIREBASE');
bool connected = false;
bool tracking = false;
Future<void> consent(bool enabled) async {
  if (!connected) return;
  tracking = enabled;
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (tracking) FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };
}

Future<void> initializeCloud(bool analytics) async {
  if (!configured) return;
  try {
    await Firebase.initializeApp();
    await FirebaseAppCheck.instance.activate();
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
    connected = true;
    await consent(analytics);
  } catch (e) {
    debugPrint('Cloud initialization failed: ${e.runtimeType}');
  }
}

User? get account => connected ? FirebaseAuth.instance.currentUser : null;
final googleSetup = GoogleSignIn.instance.initialize();
Future<String> login(String? owner, bool apple) async {
  final auth = FirebaseAuth.instance;
  if (!apple) {
    await googleSetup;
    final identity = await GoogleSignIn.instance.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: identity.authentication.idToken,
    );
    if (account == null) {
      await auth.signInWithCredential(credential);
    } else if (account!.providerData.any((p) => p.providerId == 'google.com')) {
      await account!.reauthenticateWithCredential(credential);
    } else {
      await account!.linkWithCredential(credential);
    }
  } else {
    final provider = AppleAuthProvider();
    if (account == null) {
      await auth.signInWithProvider(provider);
    } else if (account!.providerData.any(
      (p) => p.providerId == provider.providerId,
    )) {
      await account!.reauthenticateWithProvider(provider);
    } else {
      await account!.linkWithProvider(provider);
    }
  }
  if (owner != null && owner != account!.uid) {
    await auth.signOut();
    throw StateError('Account mismatch');
  }
  return account!.uid;
}

bool eligible(String id) => ['work-', 'template-', 'gear-'].any(id.startsWith);
Map<String, Json> merge(Map<String, Json> local, Map<String, Json> other) {
  final result = {...local};
  for (final e in other.entries) {
    if (eligible(e.key) && newer(result[e.key], e.value)) {
      result[e.key] = e.value;
    }
  }
  return result;
}

bool syncing = false;
CollectionReference<Json> records(String user) => FirebaseFirestore.instance
    .collection('users')
    .doc(user)
    .collection('records');
Future<Map<String, Json>> sync(String? owner, Map<String, Json> local) async {
  final user = account?.uid;
  if (user == null || user != owner || syncing) {
    throw StateError('Sign in again');
  }
  syncing = true;
  try {
    final collection = records(user);
    final remote = await collection.get(
      const GetOptions(source: Source.server),
    );
    final incoming = <String, Json>{
      for (final doc in remote.docs) doc.id: decodeRecord(doc.id, doc.data()),
    };
    final updates = <String, Json>{};
    for (final entry in merge(local, incoming).entries) {
      final id = entry.key;
      if (incoming[id] != null && !newer(incoming[id], entry.value)) {
        if (newer(local[id], entry.value)) updates[id] = entry.value;
        continue;
      }
      final ref = collection.doc(id);
      final winner = await FirebaseFirestore.instance.runTransaction<Json>((
        tx,
      ) async {
        final current = (await tx.get(ref)).data();
        if (current != null) {
          final value = decodeRecord(id, current);
          if (!newer(value, entry.value)) return value;
        }
        tx.set(ref, {
          'payload': jsonEncode(entry.value),
          'modified': entry.value['modified'],
        });
        return entry.value;
      });
      updates[id] = winner;
    }
    if (account?.uid != user) throw StateError('Account changed');
    return updates;
  } finally {
    syncing = false;
  }
}

Future<void> deleteCloud() async {
  final user = account!;
  if (syncing) throw StateError('Sync busy');
  final list = await records(user.uid)
      .get(const GetOptions(source: Source.server));
  for (final d in list.docs) {
    await d.reference.delete();
  }
  await user.delete();
}
