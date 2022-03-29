import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../constants.dart';

/// Command that purges said messages from a channel
///
/// - *This command is guild only*
Future<void> purge(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final purgeAmount = event.getArg('amount').value as int;
  // implementation
  final channel = await event.interaction.channel.getOrDownload();
  final msgs = await channel.downloadMessages(limit: purgeAmount).toList();

  try {
    await channel.bulkRemoveMessages(msgs);
    await event.respond(normalEmbed('Purged $purgeAmount messages!'));
    await logActivity(
        event,
        configDoc!.botLogChan,
        '${event.interaction.userAuthor!.mention} purged '
        '$purgeAmount messages in: <#${channel.id}>');
  } catch (e) {
    await event.respond(normalEmbed(noPermsString));
  }
}

/*
 * Args for command 
 */

/// Purge amount arg for `purge` command
///
/// - *This arg is required*
final purgeAmountArgPurge = CommandOptionBuilder(
    CommandOptionType.integer, 'amount', 'Type in amount of messages to purge',
    required: true);
