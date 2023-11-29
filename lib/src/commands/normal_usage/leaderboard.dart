import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/custom_embed_builder.dart';
import '../../command_checks.dart';
import '../../db_api/points.dart';
import '../../utils.dart';

/// Command that gets leaderboard of server
///
/// - *This command is guild only*
Future<void> leaderboard(ISlashCommandInteractionEvent event) async {
  await event.respond(normalEmbed('Retrieving...'));

  final guildId = event.interaction.guild!.id.toString();
  final leaderboard = (await getLeaderboard(guildId))
    ..sort((a, b) {
      return b!.points.compareTo(a!.points);
    });

  if (leaderboard.isEmpty) {
    throw CommandException(message: 'Leaderboard is empty.', hidden: false);
  }

  final lbEmbed = await CustomEmbedBuilder.builder(guildId.toSnowflake());
  lbEmbed.title = 'Leaderboard';
  lbEmbed.url = 'https://emboard.evolvedmesh.com/leaderboard/$guildId';

  final lbString = StringBuffer();
  for (var i = 0; i < leaderboard.length; i++) {
    final doc = leaderboard[i]!;
    if ((i + 1) <= 3) {
      lbString.write('[ :medal: ] - **${i + 1}**'
          ' **:** **<@${doc.discordId}>** | **${doc.points}** \n');
    } else {
      lbString.write('**${i + 1}**'
          ' **:** **<@${doc.discordId}>** | **${doc.points}** \n');
    }

    if (i == 10) {
      break;
    }
  }

  lbEmbed.description = lbString.toString();
  await event.editOriginalResponse(MessageBuilder.embed(lbEmbed));
}
