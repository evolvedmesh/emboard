import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/custom_embed_builder.dart';
import '../../db_api/points.dart';

/// Command that gets leaderboard of server
///
/// - *This command is guild only*
Future<void> leaderboard(ISlashCommandInteractionEvent event) async {
  final guildId = event.interaction.guild!.id.toString();
  final leaderboard = await getLeaderboard(guildId);
  leaderboard.sort((a, b) {
    return b!.points.compareTo(a!.points);
  });

  final lbEmbed = await CustomEmbedBuilder.builder(guildId.toSnowflake());
  lbEmbed.title = 'Leaderboard';
  lbEmbed.url = 'https://emboard.evolvedmesh.com/lbportal/$guildId';

  final lbString = StringBuffer();
  for (var i = 0; i < leaderboard.length; i++) {
    final doc = leaderboard[i];
    try {
      await event.client.httpEndpoints
          .fetchGuildMember(guildId.toSnowflake(), doc!.discordId);
    } catch (e) {
      continue;
    }
    if ((i + 1) <= 3) {
      lbString.write('[ :medal: ] - **${i + 1}**'
          ' **:** **<@${doc.discordId}>** | **${doc.points}** \n');
    } else {
      lbString.write('**${i + 1}**'
          ' **:** **<@${doc.discordId}>** | **${doc.points}** \n');
    }
  }

  lbEmbed.description = lbString.toString();
  await event.respond(MessageBuilder.embed(lbEmbed));
}
