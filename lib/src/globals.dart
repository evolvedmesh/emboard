// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

import 'cooldown_command_bucket.dart';

abstract class Globals {
  /*
   * DB collections 
   */
  static late final Db db;
  static late final DbCollection pointsCol;
  static late final DbCollection guildConfigCol;
  static late final DbCollection warningsCol;
  static late final DbCollection premiumGuildsCol;

  /*
   * API Keys
   */
  static late final String nasaApiKey;
  /*
   * Other 
   */
  static late final String dashApiIp;

  /// Hashed key for internal dashboard api
  static late final String dashApiKeyHash;
  static late final INyxxWebsocket bot;
  static late final CommandCooldownBucket commandBucket;
  static late final bool isDev;
  static int commandAmount = 0;

  /*
   * Methods 
   */

  /// Initialize instances
  static void init(
      Db _db,
      DbCollection _pointsColInst,
      DbCollection _guildConfigColInst,
      DbCollection _warningsColInst,
      DbCollection _premiumGuildsCol,
      String _nasaApiKey,
      String _dashApiIp,
      String _dashApiKeyHash,
      INyxxWebsocket _bot,
      bool _isDev) {
    db = _db;
    pointsCol = _pointsColInst;
    guildConfigCol = _guildConfigColInst;
    warningsCol = _warningsColInst;
    premiumGuildsCol = _premiumGuildsCol;

    nasaApiKey = _nasaApiKey;
    dashApiIp = _dashApiIp;
    dashApiKeyHash = _dashApiKeyHash;
    bot = _bot;
    isDev = _isDev;
  }
}
