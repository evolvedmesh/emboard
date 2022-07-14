import 'package:password_dart/password_dart.dart';

import 'globals.dart';

abstract class HashCrypt {
  /// Verify if input matches with stored hash
  static Future<bool> match(String incomingKey) async {
    return Password.verify(incomingKey, Globals.dashApiKeyHash);
  }

  /// Generate salted hash
  static Future<String> genSaltedHash(String key) async {
    return Password.hash(key, PBKDF2());
  }
}
