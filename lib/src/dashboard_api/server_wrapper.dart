import 'dart:typed_data';

import 'package:jaguar/jaguar.dart';
import 'package:nanoid/async.dart';

import '../blueprints/confidential.dart';
import '../globals.dart';
import '../utils.dart';
import 'auth_middleware.dart';
import 'endpoints/add_points.dart';
import 'endpoints/bot_stats.dart';
import 'endpoints/clean_leaderboard.dart';
import 'endpoints/guild.dart';
import 'endpoints/send_embed.dart';

abstract class ServerWrapper {
  static Future<void> init(
      {Uint8List? cert, Uint8List? key, Confidential? conf}) async {
    final address = Globals.isDev ? '127.0.0.1' : '0.0.0.0';
    final port = Globals.isDev ? 6970 : 443;
    final server = Jaguar(
        address: address,
        port: port,
        securityContext: Globals.isDev ? null : SecurityContext()
          ?..useCertificateChainBytes(cert!, password: conf!.sslCertPass)
          ..usePrivateKeyBytes(key!, password: conf.sslCertPass));
    // register routes
    _registerRoutes(server);
    // start server
    await server.serve();
    print(cyanStr('Emboard API on -> http://$address:$port'));
  }

  static void _registerRoutes(Jaguar server) {
    // GET
    server.getJson('/emboard/status', (ctx) async {
      try {
        // middleware
        await authMiddleware(ctx);
        // impl
        return await botStatsEndpoint(ctx);
      } on MiddlewareException catch (e) {
        return Response.json(null, statusCode: e.statusCode);
      } catch (e, trace) {
        return res500(e, trace, await nanoid());
      }
    });
    server.getJson('/emboard/get_guild/:guildId', (ctx) async {
      try {
        // middleware
        await authMiddleware(ctx);
        // impl
        return await guildEndpoint(ctx);
      } on MiddlewareException catch (e) {
        return Response.json(null, statusCode: e.statusCode);
      } catch (e, trace) {
        return res500(e, trace, await nanoid());
      }
    });

    // POST
    server.postJson('/emboard/send_embed', (ctx) async {
      try {
        // middleware
        await authMiddleware(ctx);
        // impl
        return await sendEmbedEndpoint(ctx);
      } on MiddlewareException catch (e) {
        return Response.json(null, statusCode: e.statusCode);
      } catch (e, trace) {
        return res500(e, trace, await nanoid());
      }
    });

    // PATCH
    server.patch('/emboard/add_points', (ctx) async {
      try {
        // middleware
        await authMiddleware(ctx);
        // impl
        return await addPointsEndpoint(ctx);
      } on MiddlewareException catch (e) {
        return Response.json(null, statusCode: e.statusCode);
      } catch (e, trace) {
        return res500(e, trace, await nanoid());
      }
    });

    server.patch('/emboard/clean_leaderboard', (ctx) async {
      try {
        // middleware
        await authMiddleware(ctx);
        // impl
        return await cleanLeaderboard(ctx);
      } on MiddlewareException catch (e) {
        return Response.json(null, statusCode: e.statusCode);
      } catch (e, trace) {
        return res500(e, trace, await nanoid());
      }
    });
  }
}
