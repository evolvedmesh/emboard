import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/custom_embed_builder.dart';
import '../../db_api/points.dart';
import '../../utils.dart';

/// Command that replies with user's points in said guild
///
/// - *This command is guild only*
Future<void> checkStats(ISlashCommandInteractionEvent event) async {
  // args
  var userId = event.interaction.userAuthor!.id.toString();
  if (event.args.isNotEmpty) {
    userId = event.getArg('user').value as String;
  }
  // implementation
  final guildId = event.interaction.guild!.id.toString();
  final embUser = await getPoints(guildId, userId);
  if (embUser == null) {
    await event
        .respond(normalEmbed('User must have atleast 1 point to view stats!'));
  } else {
    final embed = await CustomEmbedBuilder.builder(guildId.toSnowflake());
    embed.description = '**Points** | ${embUser.points}';
    await event.respond(createEmbed(embed));
  }
}

/*
 * Args for command 
 */

/// User arg for `checkStats` command
///
/// - *This arg is optional*
final userArgCheckStats = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to check points');
