import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../command_checks.dart';
import '../../utils.dart';

/// Command that unmutes a user
///
/// Makes use of discord's native timeout feature
///
/// - *This command is guild only*
Future<void> unmute(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final userId = event.getArg('user').value as String;
  final reason = (event.args.length > 1)
      ? (event.getArg('reason').value as String)
      : 'No reason';
  final memberToBeUnmuted =
      await (await event.interaction.guild!.getOrDownload())
          .fetchMember(userId.toSnowflake());
  if (!memberToBeUnmuted.isTimedOut) {
    throw CommandException(message: 'User is not in a timeout!');
  }
  await unmuteWrapper(event, configDoc!, event.interaction.memberAuthor!.id,
      userId.toSnowflake(), reason);
  await event.respond(normalEmbed('<@$userId> was unmuted'));
}

/*
 * Args for command
 */

/// User arg for `unmute` command
///
/// - *This arg is required*
final userArgUnmute = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to unmute',
    required: true);

/// Reason arg for `unmute` command
///
/// - *This arg is optional*
/// - *Default is `No reason`*
final reasonArgUnmute = CommandOptionBuilder(
    CommandOptionType.string, 'reason', 'The reason to unmute this user');
