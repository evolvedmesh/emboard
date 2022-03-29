import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:hex/hex.dart';
import 'package:nanoid/async.dart';

import 'globals.dart';

abstract class HashCrypt {
  /// Verify if input matches with stored hash
  static Future<bool> match(String incomingKey) async {
    final keySalt = Globals.dashApiKeyHash.split('.');
    if (keySalt.length != 2) {
      return false;
    }
    final toCompareHash = await genBlake2b('$incomingKey${keySalt.last}');
    return keySalt.first == toCompareHash;
  }

  /// Generate salted hash
  static Future<String> genSaltedHash(String key) async {
    final salt = await genBlake2b(await nanoid());
    final saltedInput = '$key$salt';
    final hashedSaltedInput = await genBlake2b(saltedInput);
    return '$hashedSaltedInput.$salt';
  }

  /// Generate a hash using SHA256 algorithm
  static Future<String> genBlake2b(String toHash) async {
    final hash = await Blake2b().hash(utf8.encode(toHash));
    return HEX.encode(hash.bytes);
  }
}
