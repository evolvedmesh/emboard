import 'dart:io';
import 'dart:convert';

import 'package:mongo_dart/mongo_dart.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import 'package:emboard/export.dart';
import 'package:yaml/yaml.dart';

Future<void> main(List<String> args) async {
  // Blocking stuff
  final cert = File(path.join(path.current, 'cert.pem')).readAsBytesSync();
  final key = File(path.join(path.current, 'key.pem')).readAsBytesSync();
  // ..

  final parsedArgs = argParser().parse(args);

  final confPath = path.join(path.current, 'confidential.yaml');
  final readConfJson = Json.from(
    loadYaml(await File(confPath).readAsString(encoding: utf8)) as Map,
  );

  final confidential = Confidential.fromJson(readConfJson);

  final db = await Db.create(confidential.dbUri);
  await db.open();

  final bot = NyxxFactory.createNyxxWebsocket(
      confidential.token, GatewayIntents.allUnprivileged)
    ..registerPlugin(Logging())
    ..registerPlugin(CliIntegration())
    ..registerPlugin(IgnoreExceptions());
  await bot.connect();

  Globals.init(
      db.collection('points'),
      db.collection('guildconfig'),
      db.collection('warnings'),
      db.collection('premium_guilds'),
      confidential.nasaApiKey,
      confidential.dashApiKeyHash,
      bot,
      parsedArgs['dart-env'] == 'dev');

  print(cyanStr('in development?: ${Globals.isDev}'));

  // event registration
  bot.onReady.listen(onReady);
  bot.eventsWs.onGuildCreate.listen(onGuildJoin);

  // presence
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
    ..registerSlashCommand(cryptoCommand)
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
    // ..registerSlashCommand(banCommand)
    ..registerSlashCommand(unbanCommand)
    ..registerSlashCommand(kickCommand)
    ..registerSlashCommand(purgeCommand)
    // config commands
    ..registerSlashCommand(configCommand)
    ..syncOnReady();

  /*
   * Dashboard API
   */
  await ServerWrapper.init(cert: cert, key: key);
}
