import 'package:mongo_dart/mongo_dart.dart';

import '../blueprints/warnings_col.dart';
import '../globals.dart';

Future<WarningsDoc?> getWarnings(String guildId, String userId) async {
  final doc = await Globals.warningsCol
      .findOne(where.eq('guildId', guildId).eq('discordId', userId));
  return WarningsDoc.fromJson(doc);
}

Future<void> addWarn(String guildId, String userId, String warnId, String modId,
    {String reason = ''}) async {
  final doc = await Globals.warningsCol
      .findOne(where.eq('guildId', guildId).eq('discordId', userId));
  final warnBody = <String, dynamic>{
    'id': warnId,
    'moderator': modId,
    'reason': reason
  };

  if (doc == null) {
    final ins = <String, dynamic>{
      'guildId': guildId,
      'discordId': userId,
      'warnings': [warnBody]
    };
    await Globals.warningsCol.insertOne(ins);
  } else {
    await Globals.warningsCol.updateOne(
        where.eq('guildId', guildId).eq('discordId', userId),
        modify.push('warnings', warnBody));
  }
}

Future<void> removeWarning(String guildId, String userId, String warnId) async {
  final warnToRemove = <String, dynamic>{'id': warnId};
  await Globals.warningsCol.updateOne(
      where.eq('guildId', guildId).eq('discordId', userId),
      modify.pull('warnings', warnToRemove));
}

Future<void> clearWarnings(String guildId, String userId) async {
  await Globals.warningsCol
      .deleteOne(where.eq('guildId', guildId).eq('discordId', userId));
}
