import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  
  Future<String> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return "success";
    } catch (e) {
      return "Login failed: ${e.toString()}";
    }
  }

  Future<String> signup(String name, String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user?.uid;
      if (uid != null) {
        await _db.collection('users').doc(uid).set({
          'name': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return "success";
    } catch (e) {
      return "Signup failed: ${e.toString()}";
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<String> changePassword(String oldPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return "No user logged in";

      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: oldPassword,
      );

      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
      return "Password changed successfully";
    } catch (e) {
      return "Failed to change password: ${e.toString()}";
    }
  }


  Future<String> changeEmail(String newEmail) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return "No user logged in";

      await user.verifyBeforeUpdateEmail(newEmail);
      return "A verification link has been sent to $newEmail";
    } catch (e) {
      return "Failed to change email: ${e.toString()}";
    }
  }
}
