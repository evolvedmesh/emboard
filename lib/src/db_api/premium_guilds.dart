import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

import '../blueprints/premium_guilds_col.dart';
import '../globals.dart';

Future<PremiumGuildsDoc?> getPremiumGuild(Snowflake guildId) async {
  return PremiumGuildsDoc.fromJson(await Globals.premiumGuildsCol
      .findOne(where.eq('guildId', guildId.id.toString())));
}
