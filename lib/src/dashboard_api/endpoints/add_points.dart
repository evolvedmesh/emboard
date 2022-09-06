import 'package:jaguar/http/http.dart';
import 'package:nyxx/nyxx.dart';

import '../../blueprints/custom_embed_builder.dart';
import '../../db_api/guild_config.dart';
import '../../db_api/points.dart';
import '../../globals.dart';
import '../../utils.dart';

Future<Response> addPointsEndpoint(Context ctx) async {
  final body = await ctx.bodyAsJsonMap() as Json;
  final authorId = body['authorId'] as String;
  final stagedIds = List<String>.from(body['stagedIds'] as List);
  final guildId = body['guildId'] as String;
  final pointsToAdd = body['pointsToAdd'] as String;

  // implementation
  final guildObj = Globals.bot.guilds.values
      .findOne((guild) => guild.id == guildId.toSnowflake());
  final users = List<IMember>.empty(growable: true);
  for (var i = 0; i < stagedIds.length; i++) {
    final user = await guildObj!.fetchMember(stagedIds[i].toSnowflake());
    users.add(user);
    await addPointsToUser(guildId, user, BigInt.parse(pointsToAdd));
  }

  final configDoc = await getGuildConfig(guildId);

  // role on point
  await roleOnPointLogic(configDoc, guildId.toSnowflake(), guildObj!, users);

  final userStr = StringBuffer();
  users.forEach((elem) {
    userStr.write('${elem.mention}\n');
  });

  final logStr = '<@$authorId> added '
      '**$pointsToAdd**:medal: to: '
      '\n\n ${userStr.toString()}';

  final logChannel = Globals.bot.channels.values
      .toList()
      .findOne((c) => c.id == configDoc.pointLogChan) as ITextChannel?;
  if (logChannel != null) {
    final emb = await CustomEmbedBuilder.builder(guildId.toSnowflake());
    emb.description = logStr;
    try {
      await logChannel.sendMessage(createEmbed(emb));
    } catch (e) {
      pass();
    }
  }

  return res200();
}
