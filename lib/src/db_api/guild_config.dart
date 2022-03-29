import 'package:mongo_dart/mongo_dart.dart';

import '../blueprints/guild_config_col.dart';
import '../globals.dart';

Future<GuildConfigDoc> getGuildConfig(String guildId) async {
  return addGuildConfig(guildId);
}

Future<GuildConfigDoc> addGuildConfig(String guildId) async {
  final doc = GuildConfigDoc.fromJson(
      await Globals.guildConfigCol.findOne(where.eq('guildId', guildId)));
  if (doc == null) {
    final ins = <String, dynamic>{
      'guildId': guildId,
      'pointlogchan': '0',
      'botlogchan': '0',
      'banonwarns': 0,
      'pointgiverrole': '0',
      'modrole': '0',
      'roproles': <dynamic>[]
    };
    final wr = await Globals.guildConfigCol.insertOne(ins);
    return GuildConfigDoc.fromJson(wr.document)!;
  } else {
    return doc;
  }
}

Future<void> delGuildConfig(String guildId) async {
  await Globals.guildConfigCol.deleteOne(where.eq('guildId', guildId));
}

/*
 * Update single elements 
 */

Future<void> editPointLogChan(String guildId, String pointLogChan) async {
  await Globals.guildConfigCol.updateOne(
      where.eq('guildId', guildId), modify.set('pointlogchan', pointLogChan));
}

Future<void> editBotLogChan(String guildId, String botLogChan) async {
  await Globals.guildConfigCol.updateOne(
      where.eq('guildId', guildId), modify.set('botlogchan', botLogChan));
}

Future<void> editBanOnWarns(String guildId, int banOnWarns) async {
  await Globals.guildConfigCol.updateOne(
      where.eq('guildId', guildId), modify.set('banonwarns', banOnWarns));
}

Future<void> editPointGiverRole(String guildId, String pointGiverRole) async {
  await Globals.guildConfigCol.updateOne(where.eq('guildId', guildId),
      modify.set('pointgiverrole', pointGiverRole));
}

Future<void> editModRole(String guildId, String modRole) async {
  await Globals.guildConfigCol
      .updateOne(where.eq('guildId', guildId), modify.set('modrole', modRole));
}
