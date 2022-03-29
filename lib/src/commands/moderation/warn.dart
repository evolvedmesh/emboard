import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../db_api/warnings.dart';

/// Command that warns a user
///
/// - *This command is guild only*
Future<void> warn(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final userId = event.getArg('user').value as String;
  final reason = event.getArg('reason').value as String;
  // implementation
  final guild = await event.interaction.guild!.getOrDownload();
  final warneeMember = await guild.fetchMember(userId.toSnowflake());
  final warnId = event.interaction.id.toString();
  final modId = event.interaction.userAuthor!.id.id.toString();
  await addWarn(guild.id.toString(), userId, warnId, modId, reason: reason);
  await event.respond(normalEmbed('Warned <@$userId> | Reason: `$reason`'));
  // dm
  try {
    await (await warneeMember.user.getOrDownload()).sendMessage(
        normalEmbed('You got warned in ${guild.name} for reason: $reason'));
  } catch (e) {
    pass();
  }
  // log
  final logStr = '<@$modId> warned <@$userId> | Reason: `$reason`';
  await logActivity(event, configDoc!.botLogChan, logStr);
  // ban on wars
  final warnDoc = await getWarnings(guild.id.toString(), userId);
  if (configDoc.banOnWarns > 0) {
    if (warnDoc!.warnings.length >= configDoc.banOnWarns) {
      await banWrapper(event, configDoc, warneeMember, reason, 1);
    }
  }
}

/*
 * Args for command 
 */

/// User arg for `warn` command
///
/// - *This arg is required*
final userArgWarn = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to warn',
    required: true);

/// Reason arg for `warn` command
///
/// - *This arg is required*
final reasonArgWarn = CommandOptionBuilder(
    CommandOptionType.string, 'reason', 'Set reason for this warning',
    required: true);
