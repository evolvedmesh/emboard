import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../constants.dart';

/// Command that kicks a user from the server
///
/// - *This command is guild only*
@Deprecated('Deprecated in favor of discord\'s in-built command')
Future<void> kick(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final userId = event.getArg('user').value as String;
  var reason = 'No reason';
  if (event.args.length > 1) {
    reason = event.getArg('reason').value as String;
  }
  // implementation
  final guild = await event.interaction.guild!.getOrDownload();

  final pms = event.interaction.memberAuthorPermissions!;
  if (pms.kickMembers) {
    await guild.kick(userId.toSnowflakeEntity(), auditReason: reason);
    await event.respond(normalEmbed('Kicked <@$userId> !'));
    await logActivity(
        event,
        configDoc!.botLogChan,
        '<@${event.interaction.userAuthor!.id}> '
        '**kicked** <@$userId> | Reason: **$reason**');
  } else {
    await event.respond(normalEmbed(noPermsString), hidden: true);
  }
}

/*
 * Args for command 
 */

/// User arg for `kick` command
///
/// - *This arg is required*
final userArgKick = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to kick',
    required: true);

/// Reason arg for `kick` command
///
/// - *This arg is optional*
final reasonArgKick = CommandOptionBuilder(
    CommandOptionType.string, 'reason', 'Type in a reason to kick');
