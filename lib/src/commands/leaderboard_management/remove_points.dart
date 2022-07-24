import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../command_checks.dart';
import '../../db_api/points.dart';
import '../../utils.dart';

/// Command that removes points from said user in said guild
///
/// - *This command is guild only*
///
/// - *This command is restricted to point giver role*
Future<void> removePoints(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final pointsArg = event.getArg('points').value as String;
  final usersArg = event.getArg('users').value as String;
  // points validity check
  try {
    BigInt.parse(pointsArg);
  } on FormatException {
    CommandException(message: 'Invalid points!');
  }
  // procesed args
  final pointsToRemove = BigInt.parse(pointsArg);
  final userIds = extractIdsFromMentions(usersArg);
  // checks
  if (!isNumeric(pointsArg)) {
    await event.respond(normalEmbed('Invalid points!'));
    return;
  }
  if (!isWholeNum(pointsToRemove)) {
    await event
        .respond(normalEmbed('Invalid points! | Only whole numbers allowed'));
    return;
  }
  if (userIds.isEmpty) {
    await event
        .respond(normalEmbed('Invalid user(s) | Remember to mention user(s)'));
    return;
  }
  if (pointsToRemove == BigInt.zero) {
    await event.respond(normalEmbed('No need to remove 0'));
    return;
  }
  // implementation
  final guildId = event.interaction.guild!.id.id.toString();
  final users = List<IUser>.empty(growable: true);
  for (var i = 0; i < userIds.length; i++) {
    final user = await event.client.httpEndpoints.fetchUser(userIds[i]);
    users.add(user);
    await removePointsFromUser(guildId, user, pointsToRemove);
  }

  final userStr = StringBuffer();
  users.forEach((elem) {
    userStr.write('${elem.mention}\n');
  });
  if (users.length > 1) {
    await event.respond(
        normalEmbed('Points removed from: \n\n ${userStr.toString()}'));
  } else {
    await event
        .respond(normalEmbed('Points removed from: ${userStr.toString()}'));
  }
  // log
  final logStr = '${event.interaction.userAuthor!.mention} removed '
      '**${pointsToRemove.toString()}**:medal: from: '
      '\n\n ${userStr.toString()}';
  await logActivity(event, configDoc!.pointLogChan, logStr);
}

/*
 * Args for command 
 */

/// Points arg for `removePoints` command
///
/// This arg is required
final pointsArgRemovePoints = CommandOptionBuilder(
    CommandOptionType.string, 'points', 'Type in points to remove from user(s)',
    required: true);

/// Users arg for `removePoints` command
///
/// This arg is required
final usersArgRemovePoints = CommandOptionBuilder(
    CommandOptionType.string, 'users', 'Mention users to remove points',
    required: true);
