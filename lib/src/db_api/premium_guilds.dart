import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

import '../blueprints/premium_guilds_col.dart';

Future<PremiumGuildsDoc?> getPremiumGuild(Snowflake guildId) async {
  // return PremiumGuildsDoc.fromJson(await Globals.premiumGuildsCol
  //     .findOne(where.eq('guildId', guildId.id.toString())));
  // NOTE: This is a mock to enable premium for all guilds
  return PremiumGuildsDoc.fromJson(<String, Object>{
    '_id': ObjectId.parse('5479e69eac1629e982af63ff'),
    'guildId': guildId.toString()
  });
}
