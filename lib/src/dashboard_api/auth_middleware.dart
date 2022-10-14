import 'package:jaguar/http/http.dart';

import '../globals.dart';
import '../hash_crypt.dart';
import '../utils.dart';

Future<void> authMiddleware(Context ctx) async {
  // ip lock dashboard
  if (!Globals.isDev) {
    if (ctx.req.connectionInfo!.remoteAddress.address != Globals.dashApiIp) {
      throw MiddlewareException(statusCode: 403);
    }
  }

  final apiKey = ctx.headers.value('Authorization');
  if (apiKey == null) {
    throw MiddlewareException(statusCode: 401);
  }

  final isMatch = await HashCrypt.match(apiKey);
  if (!isMatch) {
    throw MiddlewareException(statusCode: 401);
  }

  await botInterfaceCheckHandler(Globals.db);

  return;
}
