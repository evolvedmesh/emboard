import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../utils.dart';
import '../../db_api/points.dart';

/// Command that clears points from said user(s) in said guild
///
/// - *This command is guild only*
///
/// - *This command is restricted to point giver role*
Future<void> clearPoints(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final usersArg = event.getArg('users').value as String;
  // procesed args
  final userIds = extractIdsFromMentions(usersArg);
  // checks
  if (userIds.isEmpty) {
    await event
        .respond(normalEmbed('Invalid user(s) | Remember to mention user(s)'));
    return;
  }
  // implementation
  final guildId = event.interaction.guild!.id.id.toString();
  final users = List<IUser>.empty(growable: true);
  for (var i = 0; i < userIds.length; i++) {
    final user = await event.client.httpEndpoints.fetchUser(userIds[i]);
    users.add(user);
    await clearPointsFromUser(guildId, user.id.id.toString());
  }

  final userStr = StringBuffer();
  users.forEach((elem) {
    userStr.write('${elem.mention}\n');
  });
  if (users.length > 1) {
    await event.respond(
        normalEmbed('Points cleared from: \n\n ${userStr.toString()}'));
  } else {
    await event
        .respond(normalEmbed('Points cleared from: ${userStr.toString()}'));
  }
  // log
  final logStr =
      '${event.interaction.userAuthor!.mention} cleared points from: '
      '\n\n ${userStr.toString()}';
  await logActivity(event, configDoc!.pointLogChan, logStr);
}

/*
 * Args for command 
 */

/// Users arg for `clearPoints` command
///
/// This arg is required
final usersArgClearPoints = CommandOptionBuilder(
    CommandOptionType.string, 'users', 'Mention users to clear points',
    required: true);
