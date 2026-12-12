import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/scrypt.dart';

class HashConfig {
  final String algorithm;
  final Uint8List signerKey;
  final Uint8List saltSeparator;
  final int rounds;
  final int memCost;

  HashConfig({
    required this.algorithm,
    required this.signerKey,
    required this.saltSeparator,
    required this.rounds,
    required this.memCost,
  });

  factory HashConfig.fromJson(Map<String, dynamic> json) {
    return HashConfig(
      algorithm: json['algorithm'] as String? ?? 'SCRYPT',
      signerKey: base64Decode(json['base64_signer_key'] as String? ?? ''),
      saltSeparator: base64Decode(
        json['base64_salt_separator'] as String? ?? '',
      ),
      rounds: json['rounds'] as int? ?? 8,
      memCost: json['mem_cost'] as int? ?? 14,
    );
  }
}

class HashService {
  static final HashConfig config = HashConfig(
    algorithm: 'SCRYPT',
    signerKey: base64Decode(
      'rNJcH/BPjokZB3hl6aZI8VEdduMiD3ZgBldW25//DbIS6oXtyeSCA2+wARqsLfHowaER0rt4AUpsTV0Swa28MQ==',
    ),
    saltSeparator: base64Decode('Bw=='),
    rounds: 8,
    memCost: 14,
  );

  static final Random _random = Random.secure();

  static Uint8List _randomSalt([int length = 16]) {
    return Uint8List.fromList(
      List.generate(length, (_) => _random.nextInt(256)),
    );
  }

  static String _encode(Uint8List bytes) {
    return base64Url.encode(bytes).replaceAll(RegExp(r'=+$'), '');
  }

  static Uint8List _decode(String input) {
    return base64Url.decode(normalizeBase64(input));
  }

  static String normalizeBase64(String input) {
    final buffer = StringBuffer(input);
    while (buffer.length % 4 != 0) {
      buffer.write('=');
    }
    return buffer.toString();
  }

  static Uint8List _scryptKey(String password, Uint8List salt) {
    final kdf = Scrypt()
      ..init(
        ScryptParameters(
          1 << config.memCost,
          config.rounds,
          1,
          32,
          Uint8List.fromList([...config.saltSeparator, ...salt]),
        ),
      );
    final input = Uint8List.fromList([
      ...utf8.encode(password),
      ...config.signerKey,
    ]);
    return kdf.process(input);
  }

  static String hashPassword(String password, {Uint8List? salt}) {
    final s = salt ?? _randomSalt();
    final key = _scryptKey(password, s);
    return '${config.algorithm}\$${_encode(s)}\$${_encode(key)}';
  }

  static bool verifyPassword(String password, String stored) {
    try {
      final parts = stored.split('\$');
      if (parts.length != 3) return false;
      if (parts[0] != config.algorithm) return false;
      final salt = _decode(parts[1]);
      final key = _decode(parts[2]);
      final computed = _scryptKey(password, salt);
      return _constantTimeEq(computed, key);
    } catch (_) {
      return false;
    }
  }

  static bool _constantTimeEq(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
