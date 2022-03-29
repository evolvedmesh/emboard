import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../blueprints/points_col.dart';
import '../../utils.dart';
import '../../db_api/points.dart';
import '../../db_api/premium_guilds.dart';

/// Command that adds points to said user in said guild
///
/// - *This command is guild only*
///
/// - *This command is restricted to point giver role*
Future<void> addPoints(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final pointsArg = event.getArg('points').value as String;
  final usersArg = event.getArg('users').value as String;
  // procesed args
  final pointsToAdd = BigInt.parse(pointsArg);
  final userIds = extractIdsFromMentions(usersArg);
  // checks
  if (!isNumeric(pointsArg)) {
    await event.respond(normalEmbed('Invalid points!'));
    return;
  }
  if (!isWholeNum(pointsToAdd)) {
    await event
        .respond(normalEmbed('Invalid points! | Only whole numbers allowed'));
    return;
  }
  if (userIds.isEmpty) {
    await event
        .respond(normalEmbed('Invalid user(s) | Remember to mention user(s)'));
    return;
  }
  if (pointsToAdd == BigInt.zero) {
    await event.respond(normalEmbed('No need to add 0'));
    return;
  }
  // implementation
  final guildObj = await event.interaction.guild!.getOrDownload();
  final guildId = event.interaction.guild!.id.id.toString();
  final users = List<IMember>.empty(growable: true);
  for (var i = 0; i < userIds.length; i++) {
    final user = await guildObj.fetchMember(userIds[i]);
    users.add(user);
    await addPointsToUser(guildId, user, pointsToAdd);
  }

  final userStr = StringBuffer();
  users.forEach((elem) {
    userStr.write('${elem.mention}\n');
  });
  if (users.length > 1) {
    await event
        .respond(normalEmbed('Points added to: \n\n ${userStr.toString()}'));
  } else {
    await event.respond(normalEmbed('Points added to: ${userStr.toString()}'));
  }
  // role on point
  final preemGuild = await getPremiumGuild(event.interaction.guild!.id);
  if (preemGuild != null) {
    if (configDoc!.roproles != null) {
      final addedUsers = List<PointsDoc>.empty(growable: true);
      for (var i = 0; i < users.length; i++) {
        final doc = await getPoints(guildId, users[i].id.toString());
        addedUsers.add(doc!);
      }

      for (var i = 0; i < addedUsers.length; i++) {
        final roleToAdd = cagt(configDoc.roproles!, addedUsers[i].points);
        if (roleToAdd != null) {
          final confirmRole = guildObj.roles.values
              .toList()
              .findOne((element) => element.id == roleToAdd.id);
          if (confirmRole != null) {
            await users[i].addRole(confirmRole.id.toSnowflakeEntity(),
                auditReason: 'User reached an award point');
            // remove existing rop roles
            for (final item in configDoc.roproles!) {
              if (item.id == confirmRole.id) continue;
              await users[i].removeRole(item.id.toSnowflakeEntity(),
                  auditReason: 'Stale reward role');
            }
          }
        }
      }
    }
  }

  // log
  final logStr = '${event.interaction.userAuthor!.mention} added '
      '**${pointsToAdd.toString()}**:medal: to: '
      '\n\n ${userStr.toString()}';
  await logActivity(event, configDoc!.pointLogChan, logStr);
}

/*
 * Args for command 
 */

/// Points arg for `addPoints` command
///
/// This arg is required
final pointsArgAddPoints = CommandOptionBuilder(
    CommandOptionType.string, 'points', 'Type in points to add to user(s)',
    required: true);

/// Users arg for `addPoints` command
///
/// This arg is required
final usersArgAddPoints = CommandOptionBuilder(
    CommandOptionType.string, 'users', 'Mention users to add points',
    required: true);
