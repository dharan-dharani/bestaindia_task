import 'package:bestaindia_task/services/hash_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hash and verify roundtrip', () {
    final hash = HashService.hashPassword('password123');
    expect(HashService.verifyPassword('password123', hash), isTrue);
    expect(HashService.verifyPassword('wrong', hash), isFalse);
  });

  test('different salts produce different hashes', () {
    final h1 = HashService.hashPassword('password123');
    final h2 = HashService.hashPassword('password123');
    expect(h1, isNot(equals(h2)));
  });

  test('stored hash has three algorithm parts', () {
    final hash = HashService.hashPassword('password123');
    expect(hash.split('\$').length, 3);
    expect(hash.split('\$').first, 'SCRYPT');
  });

  test('rejects malformed stored values', () {
    expect(HashService.verifyPassword('x', 'not-a-hash'), isFalse);
    expect(HashService.verifyPassword('x', ''), isFalse);
    expect(HashService.verifyPassword('x', 'SCRYPT'), isFalse);
  });
}
