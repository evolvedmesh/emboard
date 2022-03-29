import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../constants.dart';
import '../../db_api/guild_config.dart';

/// Command that sets point log channel
///
/// - *This command is guild only*
Future<void> setPointLogChannel(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // arg
  final toSetChannel = event.getArg('channel').value as String;
  // implementation
  final guildId = event.interaction.guild!.id.toString();
  await editPointLogChan(guildId, toSetChannel);
  await event
      .respond(normalEmbed('$successEmoji | point log channel changed!'));
  final chan = event.client.channels.values
      .toList()
      .findOne((c) => c.id == toSetChannel.toSnowflake()) as ITextChannel;
  try {
    await chan
        .sendMessage(normalEmbed('Channel set to log changes in leaderboard'));
  } catch (e) {
    pass();
  }
}

/*
 * Args for command 
 */

/// Channel arg for `setPointLogChannel` command
///
/// - *This arg is required*
final channelArgSetPointLogChannel = CommandOptionBuilder(
    CommandOptionType.channel, 'channel', 'Mention channel to set',
    required: true);
