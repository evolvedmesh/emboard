import 'package:jaguar/http/http.dart';

import '../hash_crypt.dart';
import '../utils.dart';

Future<void> authMiddleware(Context ctx) async {
  final apiKey = ctx.headers.value('Authorization');
  if (apiKey == null) {
    throw MiddlewareException(statusCode: 401);
  }

  final isMatch = await HashCrypt.match(apiKey);
  if (!isMatch) {
    throw MiddlewareException(statusCode: 401);
  }

  return;
}
