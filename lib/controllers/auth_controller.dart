import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_fundraising_goal_chart/services/campaign_repository.dart';

/// The signed-in user and their profile document.
class AuthController extends ChangeNotifier {
  AuthController(this._auth, this._db, this._campaigns) {
    _authSubscription = _auth.authStateChanges().listen(_onUser);
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final CampaignRepository _campaigns;
  late final StreamSubscription<User?> _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profile;
  final _ready = Completer<void>();

  User? user;
  Map<String, dynamic> profile = const {};

  /// Completes once a saved session has been restored, so that reloading a
  /// page does not send a signed-in user back to the sign-in form.
  Future<void> get ready => _ready.future;

  bool get isSignedIn => user != null;
  String get uid => user!.uid;
  String get fullName => profile['fullName'] as String? ?? '';

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  void _onUser(User? next) {
    if (next?.uid != user?.uid) {
      _profile?.cancel();
      profile = const {};
      if (next != null) {
        _profile = _doc(next.uid).snapshots().listen((doc) {
          profile = doc.data() ?? const {};
          notifyListeners();
        }, onError: (Object e) => debugPrint('Profile unavailable: $e'));
      }
    }
    user = next;
    if (!_ready.isCompleted) _ready.complete();
    notifyListeners();
  }

  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  Future<void> signUp(String fullName, String email, String password) =>
      _guard(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await _doc(credential.user!.uid).set({
          'userID': credential.user!.uid,
          'email': email,
          'fullName': fullName,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });

  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  Future<void> signOut() => _auth.signOut();

  Future<void> updateProfile(Map<String, String> fields) => _guard(
    () => _doc(uid).set({
      ...fields,
      'userID': uid,
      'email': user!.email,
    }, SetOptions(merge: true)),
  );

  Future<void> changePassword(String current, String next) => _guard(() async {
    await _reauthenticate(current);
    await user!.updatePassword(next);
  });

  Future<void> deleteAccount(String password) => _guard(() async {
    await _reauthenticate(password);
    final account = user!;
    await _profile?.cancel();
    await _campaigns.deleteEverything(account.uid);
    await account.delete();
  });

  Future<void> _reauthenticate(String password) =>
      user!.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user!.email!, password: password),
      );

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw UserFacingException(authErrorMessage(e.code));
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _profile?.cancel();
    super.dispose();
  }
}

String authErrorMessage(String code) => switch (code) {
  'invalid-email' => 'That email address is not valid.',
  'invalid-credential' ||
  'invalid-login-credentials' ||
  'user-not-found' ||
  'wrong-password' => 'The email or password is incorrect.',
  'email-already-in-use' =>
    'An account with this email already exists. Try signing in.',
  'weak-password' ||
  'password-does-not-meet-requirements' => 'Please choose a stronger password.',
  'user-disabled' => 'This account has been disabled.',
  'too-many-requests' => 'Too many attempts. Please wait and try again.',
  'network-request-failed' =>
    'No connection. Check your internet and try again.',
  _ => 'Something went wrong. Please try again.',
};
