import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/user_model.dart';
import 'hash_service.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserModel?> signInWithEmailAndPassword(
      String email, String password) async {
    final snapshot = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final user = UserModel.fromMap(snapshot.docs.first.data(), snapshot.docs.first.id);

    if (HashService.verifyPassword(password, user.password)) {
      return user;
    }

    // Migrate legacy plaintext passwords to hashed storage.
    if (user.password == password) {
      final hashed = HashService.hashPassword(password);
      await _firestore
          .collection('users')
          .doc(user.uid)
          .update({'password': hashed});
      return user.copyWith(password: hashed);
    }

    return null;
  }

  Future<UserModel?> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    final existing = await _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) return null;

    final uid = DateTime.now().millisecondsSinceEpoch.toString();
    final userModel = UserModel(
      uid: uid,
      email: email,
      password: HashService.hashPassword(password),
      role: role,
      name: name,
    );

    await _firestore.collection('users').doc(uid).set(userModel.toMap());

    return userModel;
  }

  Future<bool> changePassword(
      String uid, String currentPassword, String newPassword) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return false;
    final stored = doc.data()!['password'] as String? ?? '';
    if (!HashService.verifyPassword(currentPassword, stored)) return false;

    await _firestore
        .collection('users')
        .doc(uid)
        .update({'password': HashService.hashPassword(newPassword)});
    return true;
  }

  Future<void> signOut() async {}

  Stream<List<UserModel>> getUsers() {
    return _firestore.collection('users').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => UserModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> updateUser(UserModel user) async {
    final data = user.toMap();
    final password = data['password'] as String? ?? '';
    final algoPrefix = '${HashService.config.algorithm}\$';
    if (password.isNotEmpty && !password.startsWith(algoPrefix)) {
      data['password'] = HashService.hashPassword(password);
    } else if (password.isEmpty) {
      data.remove('password');
    }
    await _firestore.collection('users').doc(user.uid).update(data);
  }

  Future<void> deleteUser(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }
}
