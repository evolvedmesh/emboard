import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../command_checks.dart';
import '../../utils.dart';

/// Command that mutes a user
///
/// Makes use of discord's native timeout feature
///
/// - *This command is guild only*
@Deprecated('Deprecated in favor of discord\'s in-built command')
Future<void> mute(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final userId = event.getArg('user').value as String;
  final strDuration = event.getArg('duration').value as String;
  final reason = (event.args.length > 2)
      ? event.getArg('reason').value as String
      : 'No reason specified';

  final timeoutDuration = convStrDuration(strDuration);
  final timeoutDurationReadable = readableDuration(timeoutDuration);
  final timeoutUntil = DateTime.now().add(timeoutDuration);
  try {
    await muteWrapper(event, configDoc!, event.interaction.memberAuthor!.id,
        userId.toSnowflake(), timeoutUntil, timeoutDurationReadable, reason);
  } on IHttpResponseError catch (e, trace) {
    if (e.errorCode == 403) {
      await event.respond(
          normalEmbed('I don\'t have permission to mute this user!'),
          hidden: true);
      return;
    }

    await fatalCommandErrorResponse(event, e, trace);
    return;
  }
  await event.respond(normalEmbed(
      '<@$userId> has been muted for **$timeoutDurationReadable**'));
}

/*
 * Args for command
 */

/// User arg for `mute` command
///
/// - *This arg is required*
final userArgMute = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to mute',
    required: true);

/// Timeout duration arg for `mute` command
final timeoutUntilArgMute = CommandOptionBuilder(
    CommandOptionType.string, 'duration', 'Duration of this mute -> 5m|1h|1d',
    required: true);

/// Reason arg for `mute` command
///
/// - *This arg is optional*
/// - *Default is `No reason`*
final reasonArgMute = CommandOptionBuilder(
    CommandOptionType.string, 'reason', 'The reason to mute this user');
