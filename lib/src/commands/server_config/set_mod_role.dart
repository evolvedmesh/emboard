import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../constants.dart';
import '../../db_api/guild_config.dart';

/// Command that sets mod role
///
/// - *This command is guild only*
Future<void> setModRole(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // arg
  final role = event.getArg('role').value as String;
  // implementation
  final guildId = event.interaction.guild!.id.toString();
  await editModRole(guildId, role);
  await event.respond(normalEmbed('$successEmoji | changed moderator role!'));
  // log
  await logActivity(
      event,
      configDoc!.botLogChan,
      '${event.interaction.userAuthor!.mention} '
      'set moderator role to <@&$role>');
}

/*
 * Args for command 
 */

/// Role arg for `setModRole` command
///
/// - *This arg is required*
final roleArgSetModRole = CommandOptionBuilder(
    CommandOptionType.role, 'role', 'Mention role to set',
    required: true);
