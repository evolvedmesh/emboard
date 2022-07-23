import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';

/// Command that bans a user from server
///
/// - *This command is guild only*
@Deprecated('Deprecated in favor of discord\'s in-built command')
Future<void> ban(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final userId = event.getArg('user').value as String;
  var delMsgDays = 0;
  var reason = 'No reason';
  if (event.args.length > 1) {
    reason = event.getArg('reason').value as String;
  }
  if (event.args.length > 2) {
    delMsgDays = event.getArg('del-msg-days').value as int;
  }
  // implementation
  final toBeBanned = await (await event.interaction.guild!.getOrDownload())
      .fetchMember(userId.toSnowflake());
  await banWrapper(event, configDoc!, toBeBanned, reason, delMsgDays);
}

/*
 * Args for command 
 */

/// User arg for `ban` command
///
/// - *This arg is required*
final userArgBan = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to ban',
    required: true);

/// Reason arg for `ban` command
///
/// - *This arg is optional*
/// - *Default is `No reason`*
final reasonArgBan = CommandOptionBuilder(
    CommandOptionType.string, 'reason', 'Type in a reason to ban');

/// DeleteMessageDays arg for `ban` command
///
/// - *This arg is optional*
/// - *Default does not delete any messages*
final delMsgDaysArgBan = CommandOptionBuilder(
    CommandOptionType.integer,
    'del-msg-days',
    'Type in an amount to delete said days worth of messages by user');
