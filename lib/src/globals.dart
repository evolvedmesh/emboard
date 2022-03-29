import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

import 'cooldown_command_bucket.dart';

abstract class Globals {
  /*
   * DB collections 
   */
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
  /// Hashed key for internal dashboard api
  static late final String dashApiKeyHash;
  static late final INyxxWebsocket bot;
  static final commandBucket = CooldownCommandBucket();
  static late final bool isDev;

  /*
   * Methods 
   */

  /// Initialize instances
  static void init(
      DbCollection _pointsColInst,
      DbCollection _guildConfigColInst,
      DbCollection _warningsColInst,
      DbCollection _premiumGuildsCol,
      String _nasaApiKey,
      String _dashApiKeyHash,
      INyxxWebsocket _bot,
      bool _isDev) {
    pointsCol = _pointsColInst;
    guildConfigCol = _guildConfigColInst;
    warningsCol = _warningsColInst;
    premiumGuildsCol = _premiumGuildsCol;

    nasaApiKey = _nasaApiKey;
    dashApiKeyHash = _dashApiKeyHash;
    bot = _bot;
    isDev = _isDev;
  }
}
