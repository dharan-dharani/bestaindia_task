import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/user_model.dart';
import 'hash_service.dart';
import 'email_service.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const Duration _otpExpiry = Duration(minutes: 5);
  static const int _otpLength = 6;
  static const int _maxAttempts = 5;
  static const int _maxResendPerHour = 3;

  final Random _random = Random.secure();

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

  /// Step 1: Request password reset. Checks Firestore for the email, generates
  /// an OTP, stores its SHA-256 hash in password_resets, and sends the OTP via
  /// EmailJS. Always returns a generic response to prevent email enumeration.
  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    final trimmed = email.trim().toLowerCase();

    final userSnapshot = await _firestore
        .collection('users')
        .where('email', isEqualTo: trimmed)
        .limit(1)
        .get();

    if (userSnapshot.docs.isEmpty) {
      return _genericResetResponse();
    }

    final userDoc = userSnapshot.docs.first;
    final uid = userDoc.id;

    final now = DateTime.now();
    final expiresAt = now.add(_otpExpiry);

    final otp = _generateOTP();
    final otpHash = _sha256(otp);

    final resendSnapshot = await _firestore
        .collection('password_resets')
        .where('email', isEqualTo: trimmed)
        .where('createdAt', isGreaterThan: Timestamp.fromDate(
          now.subtract(const Duration(hours: 1)),
        ))
        .get();
    if (resendSnapshot.docs.length >= _maxResendPerHour) {
      return _genericResetResponse();
    }

    await _firestore.collection('password_resets').doc(uid).set({
      'uid': uid,
      'email': trimmed,
      'otpHash': otpHash,
      'createdAt': Timestamp.fromDate(now),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'used': false,
      'attempts': 0,
    });

    final emailSent = await EmailService.sendOTP(
      toEmail: trimmed,
      otp: otp,
      expiryMinutes: _otpExpiry.inMinutes.toString(),
    );

    if (!emailSent) {
      await _firestore.collection('password_resets').doc(uid).delete();
    }

    return _genericResetResponse();
  }

  /// Step 2: Verify OTP client-side. Fetches the reset record, checks expiry,
  /// attempt limit, and used flag, then compares the SHA-256 hash of the
  /// entered OTP against the stored hash. On success marks the record as
  /// verified so a password reset can proceed.
  Future<bool> verifyOTP(String email, String otp) async {
    final trimmed = email.trim().toLowerCase();
    final resetDoc = _firestore.collection('password_resets').doc(trimmed);

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(resetDoc);
      if (!snapshot.exists) return false;

      final data = snapshot.data() as Map<String, dynamic>;
      if (data['used'] == true) return false;
      if (data['verified'] == true) return false;

      final attempts = (data['attempts'] as int? ?? 0) + 1;
      if (attempts > _maxAttempts) {
        transaction.update(resetDoc, {'attempts': attempts});
        return false;
      }

      final expiresAt = (data['expiresAt'] as Timestamp?)?.toDate();
      if (expiresAt == null || expiresAt.isBefore(DateTime.now())) {
        transaction.update(resetDoc, {'attempts': attempts});
        return false;
      }

      final enteredHash = _sha256(otp);
      final storedHash = data['otpHash'] as String? ?? '';
      if (enteredHash != storedHash) {
        transaction.update(resetDoc, {'attempts': attempts});
        return false;
      }

      transaction.update(resetDoc, {
        'verified': true,
        'attempts': attempts,
      });
      return true;
    });
  }

  /// Step 3: Reset password client-side. Requires a verified, unused reset
  /// record. Hashes the new password with SCRYPT, updates the existing user
  /// document (preserving UID, email, name, role), and invalidates the reset
  /// record by marking it used.
  Future<bool> resetPassword(String email, String newPassword) async {
    final trimmed = email.trim().toLowerCase();
    final resetDoc = _firestore.collection('password_resets').doc(trimmed);
    final userDoc = _firestore.collection('users').doc(trimmed);

    return _firestore.runTransaction((transaction) async {
      final resetSnapshot = await transaction.get(resetDoc);
      if (!resetSnapshot.exists) return false;

      final resetData = resetSnapshot.data() as Map<String, dynamic>;
      if (resetData['used'] == true) return false;
      if (resetData['verified'] != true) return false;

      final expiresAt = (resetData['expiresAt'] as Timestamp?)?.toDate();
      if (expiresAt == null || expiresAt.isBefore(DateTime.now())) {
        return false;
      }

      final userSnapshot = await transaction.get(userDoc);
      if (!userSnapshot.exists) return false;

      final hashedPassword = HashService.hashPassword(newPassword);
      transaction.update(userDoc, {'password': hashedPassword});
      transaction.update(resetDoc, {
        'used': true,
        'verified': false,
      });
      return true;
    });
  }

  Map<String, dynamic> _genericResetResponse() {
    return {
      'message':
          'If an account exists for this email, an OTP has been sent to it.',
    };
  }

  String _generateOTP() {
    final values = List<int>.generate(_otpLength, (_) => _random.nextInt(10));
    return values.join();
  }

  String _sha256(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return base64Encode(digest.bytes);
  }
}

