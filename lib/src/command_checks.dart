import 'dart:convert';

import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import 'blueprints/guild_config_col.dart';
import 'constants.dart';
import 'db_api/premium_guilds.dart';
import 'globals.dart';
import 'utils.dart';

/*
 * Command check execptions
 */

class CommandException implements Exception {
  /// This string will be the reply to command
  final String message;
  final bool hidden;

  CommandException({this.message = '', this.hidden = true});
}

/*
 * Global check
 */

bool _isGuild(ISlashCommandInteractionEvent event) {
  if (event.interaction.guild == null) {
    return false;
  } else {
    return true;
  }
}

/// Check that apply to all commands
///
/// Set `guildCheck` to false to disable guild only command check
Future<void> globalCommandCheck(ISlashCommandInteractionEvent event,
    {bool guildCheck = true, bool isPremium = false}) async {
  // check list
  if (guildCheck) {
    if (!_isGuild(event)) {
      throw CommandException(message: 'This command is guild only');
    }
  }
  if (isPremium) await isGuildPremium(event);
  await botInterfaceCheckHandler(Globals.db);
}

/*
 * Custom checks
 */

/// Checks if author has point giver role
Future<void> pointGiverRoleCheck(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // check if user is a server manager
  final isManager = event.interaction.memberAuthorPermissions!.manageGuild;
  if (isManager) return;

  final pgRole = configDoc!.pointGiverRole;
  final isPgRoleExist =
      event.interaction.memberAuthor!.roles.any((role) => role.id == pgRole);
  if (!isPgRoleExist) {
    throw CommandException(
        message: 'You don\'t have the permission to use this command!');
  }
}

/// Checks if author has mod role
Future<void> modRoleCheck(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // check if user is a server manager
  final isManager = event.interaction.memberAuthorPermissions!.manageGuild;
  if (isManager) return;

  final modRole = configDoc!.modRole;
  final isModRoleExist =
      event.interaction.memberAuthor!.roles.any((role) => role.id == modRole);
  if (!isModRoleExist) {
    throw CommandException(
        message: 'You don\'t have the permission to use this command!');
  }
}

/// Checks if author has manage server permission
Future<void> guildManagerCheck(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // check if user is a server manager
  final isManager = event.interaction.memberAuthorPermissions!.manageGuild;
  if (isManager) return;

  if (!isManager) {
    throw CommandException(
        message: 'You don\'t have the permission to use this command!');
  }
}

/// Handles cooldown for author
Future<void> commandCooldownCheck(
    ISlashCommandInteractionEvent event, String commandId,
    {Duration duration = const Duration(seconds: 30)}) async {
  final user = Globals.commandBucket.findUser(commandId, event);
  if (user == null) {
    await Globals.commandBucket.triggerCooldown(commandId, event, duration);
    return;
  } else {
    final userCooldownStatus = user.cooldownStatus(duration);
    if (!userCooldownStatus.inCooldown) {
      await Globals.commandBucket.triggerCooldown(commandId, event, duration);
    } else {
      final tl = readableDuration(userCooldownStatus.timeLeft);
      throw CommandException(message: 'You are in cooldown! | Retry in: $tl');
    }
  }
}

/// Checks if guild is premium
Future<void> isGuildPremium(ISlashCommandInteractionEvent event) async {
  final preemGuild = await getPremiumGuild(event.interaction.guild!.id);
  if (preemGuild == null) {
    throw CommandException(
        message:
            'Premium only command! | Get premium -> https://emboard.evolvedmesh.com/premium');
  }
}

/*
 * Check responses
 */

/// Respond to server error with specified command id
Future<void> fatalCommandErrorResponse(
    ISlashCommandInteractionEvent event, Object error, StackTrace stackTrace,
    {bool disable = false}) async {
  if (disable) {
    print(error);
    print(stackTrace);
    return;
  }
  final interactionId = event.interaction.id.toString();
  await event.respond(normalEmbed('Fatal error | Error code: $interactionId'));

  await fataErrorResponse(error, stackTrace, interactionId);
}
