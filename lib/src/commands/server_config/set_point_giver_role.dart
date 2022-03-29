import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../constants.dart';
import '../../db_api/guild_config.dart';

/// Command that sets point giver role
///
/// - *This command is guild only*
Future<void> setPointGiverRole(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // arg
  final role = event.getArg('role').value as String;
  // implementation
  final guildId = event.interaction.guild!.id.toString();
  await editPointGiverRole(guildId, role);
  await event.respond(normalEmbed('$successEmoji | point giver role changed!'));
  // log
  await logActivity(
      event,
      configDoc!.botLogChan,
      '${event.interaction.userAuthor!.mention} '
      'set point giver role to <&@$role>');
}

/*
 * Args for command 
 */

/// Role arg for `setPointGiverRole` command
///
/// - *This arg is required*
final roleArgSetPointGiverRole = CommandOptionBuilder(
    CommandOptionType.role, 'role', 'Mention role to set',
    required: true);
