import 'dart:io';
import 'dart:convert';

import 'package:emboard/src/cooldown_command_bucket.dart';
import 'package:mongo_dart/mongo_dart.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import 'package:emboard/export.dart';
import 'package:yaml/yaml.dart';

Future<void> main(List<String> args) async {
  final cert = await File(path.join(path.current, 'cert.pem')).readAsBytes();
  final key = await File(path.join(path.current, 'key.pem')).readAsBytes();

  // ..

  final parsedArgs = argParser().parse(args);

  final confPath = path.join(path.current, 'confidential.yaml');
  final readConfJson = Json.from(
    loadYaml(await File(confPath).readAsString(encoding: utf8)) as Map,
  );

  final confidential = Confidential.fromJson(readConfJson);

  final db = await Db.create(confidential.dbUri);
  await db.open();

  // test connection
  var testRetries = 1;
  while (true) {
    try {
      if (testRetries > 10) {
        print('Connection test retry limit reached.');
        break;
      }

      if (testRetries > 1) {
        await db.open();
      }

      print('Testing connection ($testRetries)');
      await db.collection('points').findOne(where.eq('_id', 'test'));
    } catch (e) {
      print('Connection test failed, closing db connection and retrying..');
      testRetries += 1;
      await db.close();
      continue;
    }
    break;
  }

  final bot = NyxxFactory.createNyxxWebsocket(
      confidential.token, GatewayIntents.allUnprivileged)
    ..registerPlugin(CliIntegration());
  await bot.connect();

  Globals.init(
      db,
      db.collection('points'),
      db.collection('guildconfig'),
      db.collection('warnings'),
      db.collection('premium_guilds'),
      confidential.nasaApiKey,
      confidential.dashApiIp,
      confidential.dashApiKeyHash,
      bot,
      parsedArgs['dart-env'] == 'dev');

  if (Globals.isDev) {
    bot.registerPlugin(Logging());
  }
  if (!Globals.isDev) {
    bot.registerPlugin(IgnoreExceptions());
  }

  print(cyanStr('in development?: ${Globals.isDev}'));

  // event registration
  bot.onReady.listen(onReady);
  bot.eventsWs.onGuildCreate.listen(onGuildJoin);

  // PERIODIC_JOB(mins): 2
  await loopTaskAsync(const Duration(minutes: 2), (timer) async {
    bot.setPresence(PresenceBuilder.of(
        activity: ActivityBuilder(
            'over ${bot.guilds.length} guilds!', ActivityType.watching)));

    if (!Globals.isDev) {
      await http.post(
          Uri.parse('https://top.gg/api/bot/668178702328266760/stats'),
          headers: {'Authorization': confidential.topggToken},
          body: {'server_count': Globals.bot.guilds.length});
    }
  });

  IInteractions.create(WebsocketInteractionBackend(bot))
    // normal usage commands
    ..registerSlashCommand(pingCommand)
    ..registerSlashCommand(leaderboardCommand)
    ..registerSlashCommand(checkStatsCommand)
    ..registerSlashCommand(warningsCommand)
    // fun commands
    ..registerSlashCommand(memeCommand)
    ..registerSlashCommand(spaceCommand)
    // leaderboard management commands
    ..registerSlashCommand(addPointsCommand)
    ..registerSlashCommand(removePointsCommand)
    ..registerSlashCommand(clearPointsCommand)
    // moderation commands
    ..registerSlashCommand(warnCommand)
    ..registerSlashCommand(removeWarningCommand)
    ..registerSlashCommand(muteCommand)
    ..registerSlashCommand(unmuteCommand)
    ..registerSlashCommand(clearWarningsCommand)
    ..registerSlashCommand(unbanCommand)
    ..registerSlashCommand(purgeCommand)
    // config commands
    ..registerSlashCommand(configCommand)
    ..syncOnReady();

  // init cooldown bucket
  Globals.commandBucket =
      CommandCooldownBucket.createEmptyBucket(Globals.commandAmount);

  /*
   * Dashboard API
   */
  await ServerWrapper.init(cert: cert, key: key);
}
