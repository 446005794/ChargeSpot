import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  // Create account

Future<UserCredential> register({
  required String fullName,
  required String email,
  required String phone,
  required String password,
}) async {
  final credential = await _auth.createUserWithEmailAndPassword(
    email: email.trim(),
    password: password,
  );

  final user = credential.user!;

  await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .set({
    'uid': user.uid,
    'fullName': fullName.trim(),
    'email': email.trim(),
    'phone': phone.trim(),
    'role': 'driver',
    'createdAt': FieldValue.serverTimestamp(),
  });

  return credential;
}


  // Sign in
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }
// Get user role
Future<String> getUserRole() async {
  final user = _auth.currentUser;

  if (user == null) {
    throw StateError('No authenticated user.');
  }

  final document = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .get();

  final role = document.data()?['role'];

  if (role != 'driver' && role != 'admin') {
    throw StateError('Invalid user role.');
  }

  return role as String;
}
  // Reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // Sign out
  Future<void> logout() async {
    await _auth.signOut();
  }
}