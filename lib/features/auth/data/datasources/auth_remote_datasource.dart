import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

/// Talks directly to FirebaseAuth + Firestore. All Firebase-specific error
/// codes are translated into our own [AuthException]/[ServerException]
/// types here, so nothing above this layer needs to know about Firebase.
abstract class AuthRemoteDataSource {
  Stream<UserModel?> authStateChanges();
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(String name, String email, String password, UserRole role);
  Future<UserModel> signInWithGoogle();
  Future<void> sendPasswordResetEmail(String email);
  Future<UserModel> getCurrentUser();
  Future<void> updateProfile(UserModel user);
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final fb.FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
    required this.googleSignIn,
  });

  CollectionReference<Map<String, dynamic>> get _users =>
      firestore.collection(AppConstants.usersCollection);

  @override
  Stream<UserModel?> authStateChanges() {
    return firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      final doc = await _users.doc(user.uid).get();
      if (!doc.exists) return null;
      return UserModel.fromJson(doc.data()!, user.uid);
    });
  }

  @override
  Future<UserModel> signIn(String email, String password) async {
    try {
      final cred = await firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      final doc = await _users.doc(cred.user!.uid).get();
      if (!doc.exists) throw AuthException('User profile not found.');
      return UserModel.fromJson(doc.data()!, cred.user!.uid);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  @override
  Future<UserModel> signUp(String name, String email, String password, UserRole role) async {
    try {
      final cred = await firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
      await cred.user!.updateDisplayName(name);

      final model = UserModel(
        id: cred.user!.uid,
        name: name,
        email: email,
        role: role,
        createdAt: DateTime.now(),
      );
      await _users.doc(cred.user!.uid).set(model.toJson());
      return model;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) throw AuthException('Google sign-in cancelled.');
      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCred = await firebaseAuth.signInWithCredential(credential);
      final doc = await _users.doc(userCred.user!.uid).get();

      if (doc.exists) {
        return UserModel.fromJson(doc.data()!, userCred.user!.uid);
      }
      // First time Google sign-in -> create a job-seeker profile by default.
      final model = UserModel(
        id: userCred.user!.uid,
        name: userCred.user!.displayName ?? 'User',
        email: userCred.user!.email ?? '',
        photoUrl: userCred.user!.photoURL,
        role: UserRole.jobSeeker,
        createdAt: DateTime.now(),
      );
      await _users.doc(userCred.user!.uid).set(model.toJson());
      return model;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseError(e));
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final user = firebaseAuth.currentUser;
    if (user == null) throw AuthException('Not signed in.');
    final doc = await _users.doc(user.uid).get();
    if (!doc.exists) throw AuthException('User profile not found.');
    return UserModel.fromJson(doc.data()!, user.uid);
  }

  @override
  Future<void> updateProfile(UserModel user) async {
    await _users.doc(user.id).set(user.toJson(), SetOptions(merge: true));
  }

  @override
  Future<void> signOut() async {
    await Future.wait([firebaseAuth.signOut(), googleSignIn.signOut()]);
  }

  String _mapFirebaseError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found for that email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with that email.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'That email address looks invalid.';
      default:
        return e.message ?? 'Authentication error.';
    }
  }
}
