import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';

/// Command that unbans a user
///
/// - *This command is guild only*
Future<void> unban(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final userId = event.getArg('id').value as String;
  var reason = 'No reason';
  if (event.args.length > 1) {
    reason = event.getArg('reason').value as String;
  }
  // implementation
  final guild = await event.interaction.guild!.getOrDownload();
  final bans = await guild.getBans().toList();
  final banMatch =
      bans.findOne((element) => element.user.id == userId.toSnowflake());
  if (banMatch != null) {
    await unbanWrapper(event, configDoc!, guild,
        event.interaction.userAuthor!.id, userId.toSnowflake(), reason);
  } else {
    await event.respond(normalEmbed('User is not amongst ban list!'));
  }
}

/*
 * Args for command 
 */

/// ID arg for `unban` command
///
/// - *This arg is required*
final idArgUnBan = CommandOptionBuilder(
    CommandOptionType.string, 'id', 'Type in a banned user\'s id',
    required: true);

/// Reason arg for `unban` command
///
/// - *This arg is optional*
final reasonArgUnBan = CommandOptionBuilder(
    CommandOptionType.string, 'reason', 'Type in a reason to unban');
