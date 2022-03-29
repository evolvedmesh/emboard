import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../constants.dart';
import '../../db_api/warnings.dart' as warn_api;
import '../../utils.dart';

/// Command that removes a warning from a user
///
/// - *This command is guild only*
Future<void> removeWarning(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  final guildId = event.interaction.guild!.id.id.toString();
  // args
  final userId = event.getArg('user').value as String;
  final warnId = event.getArg('id').value as String;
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
  final warningToRemove =
      warnDoc.warnings.findOne((element) => element.id == warnId);
  if (warningToRemove == null) {
    await event.respond(normalEmbed('Could not find the matching warning!'));
    return;
  } else {
    await warn_api.removeWarning(guildId, userId, warnId);
    await event.respond(normalEmbed('$successEmoji | Removed warning!'));
  }
  // log
  await logActivity(
      event,
      event.interaction.channel.id,
      '**${event.interaction.userAuthor!.mention}** '
      'removed warning: `$warnId` from <@$userId>');
}

/*
 * Args for command 
 */

/// User arg for `removeWarning` command
///
/// - *This arg is required*
final userArgRemoveWarning = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to remove warning',
    required: true);

/// ID arg for `removeWarning` command
///
/// - *This arg is required*
final idArgRemoveWarning = CommandOptionBuilder(
    CommandOptionType.string, 'id', 'Type in the warning id',
    required: true);
