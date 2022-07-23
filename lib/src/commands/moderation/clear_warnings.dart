import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../constants.dart';
import '../../db_api/warnings.dart' as warn_api;
import '../../utils.dart';

/// Command that clears all warnings from a user
///
/// - *This command is guild only*
Future<void> clearWarnings(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  final guildId = event.interaction.guild!.id.id.toString();
  // args
  final userId = event.getArg('user').value as String;
  // checks
  final warnDoc = await warn_api.getWarnings(guildId, userId);
  if (warnDoc == null) {
    await event.respond(normalEmbed('User has no warnings'));
    return;
  } else if (warnDoc.warnings.isEmpty) {
    await event.respond(normalEmbed('User has no warnings'));
    return;
  }
  // implementation
  await warn_api.clearWarnings(guildId, userId);
  await event.respond(normalEmbed('$successEmoji | Cleared all warnings!'));
  // log
  await logActivity(
      event,
      configDoc!.botLogChan,
      '**${event.interaction.userAuthor!.mention}** '
      'cleared all warnings from **<@$userId>**');
}

/*
 * Args for command 
 */

/// User arg for `clearWarnings` command
///
/// - *This arg is required*
final userArgClearWarnings = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to clear warnings',
    required: true);
