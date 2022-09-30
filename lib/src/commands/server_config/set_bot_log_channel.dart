import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../constants.dart';
import '../../db_api/guild_config.dart';

/// Command that sets bot log channel
///
/// - *This command is guild only*
Future<void> setBotLogChannel(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // arg
  final toSetChannel = event.getArg('channel').value as String;
  // implementation
  final guildId = event.interaction.guild!.id.toString();
  await editBotLogChan(guildId, toSetChannel);
  await event.respond(normalEmbed('$successEmoji | bot log channel changed!'));
  try {
    await event.client.httpEndpoints.sendMessage(toSetChannel.toSnowflake(),
        normalEmbed('Channel set to log important bot usage'));
  } catch (e) {
    pass();
  }
}

/*
 * Args for command 
 */

/// Channel arg for `setBotLogChannel` command
///
/// - *This arg is required*
final channelArgSetBotLogChannel = CommandOptionBuilder(
    CommandOptionType.channel, 'channel', 'Mention channel to set',
    required: true);
