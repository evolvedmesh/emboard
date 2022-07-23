import 'package:nyxx_interactions/nyxx_interactions.dart';

import 'command_checks.dart';
import 'commands/fun/crypto_price.dart';
import 'commands/fun/meme.dart';
import 'commands/fun/space_potd.dart';
import 'commands/leaderboard_management/add_points.dart';
import 'commands/leaderboard_management/clear_points.dart';
import 'commands/leaderboard_management/remove_points.dart';
import 'commands/moderation/ban.dart';
import 'commands/moderation/clear_warnings.dart';
import 'commands/moderation/kick.dart';
import 'commands/moderation/mute.dart';
import 'commands/moderation/purge.dart';
import 'commands/moderation/remove_warning.dart';
import 'commands/moderation/unban.dart';
import 'commands/moderation/unmute.dart';
import 'commands/moderation/warn.dart';
import 'commands/normal_usage/check_stats.dart';
import 'commands/normal_usage/leaderboard.dart';
import 'commands/normal_usage/ping.dart';
import 'commands/normal_usage/warnings.dart';
import 'commands/server_config/set_ban_on_warns.dart';
import 'commands/server_config/set_bot_log_channel.dart';
import 'commands/server_config/set_mod_role.dart';
import 'commands/server_config/set_point_giver_role.dart';
import 'commands/server_config/set_point_log_channel.dart';
import 'db_api/guild_config.dart';
import 'utils.dart';

/*
 * Normal usage commands 
 */

final pingCommand =
    SlashCommandBuilder('ping', 'Get bot latency in milliseconds', [])
      ..preRegistration()
      ..registerHandler((event) async {
        try {
          // const commandId = '1000';
          // checks
          await globalCommandCheck(event, guildCheck: false);
          // command
          await ping(event);
        } on CommandException catch (e) {
          await event.respond(normalEmbed(e.message), hidden: e.hidden);
        } catch (e, trace) {
          await fatalCommandErrorResponse(event, e, trace);
        }
      });

final leaderboardCommand =
    SlashCommandBuilder('leaderboard', 'Get server\'s leaderboard', [])
      ..preRegistration()
      ..registerHandler((event) async {
        try {
          const commandId = '1001';
          // checks
          await globalCommandCheck(event);
          // custom checks
          await commandCooldownCheck(event, commandId,
              duration: const Duration(seconds: 60));
          // command
          await leaderboard(event);
        } on CommandException catch (e) {
          await event.respond(normalEmbed(e.message), hidden: e.hidden);
        } catch (e, trace) {
          await fatalCommandErrorResponse(event, e, trace);
        }
      });

final checkStatsCommand = SlashCommandBuilder('checkstats',
    'Get points of yourself or mentioned user', [userArgCheckStats])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      const commandId = '1002';
      // checks
      await globalCommandCheck(event);
      // custom checks
      await commandCooldownCheck(event, commandId);
      // command
      await checkStats(event);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

final warningsCommand = SlashCommandBuilder(
    'warnings', 'Get warnings of yourself or mentioned user', [userArgWarnings])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      const commandId = '1003';
      // checks
      await globalCommandCheck(event, isPremium: true);
      // custom checks
      await commandCooldownCheck(event, commandId,
          duration: const Duration(seconds: 10));
      // command
      await warnings(event);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

/*
 * Fun commands [extends normal usage] 
 */

final memeCommand =
    SlashCommandBuilder('meme', 'Replies with a random meme from r/memes', [])
      ..preRegistration()
      ..registerHandler((event) async {
        try {
          const commandId = '1004';
          // checks
          await commandCooldownCheck(event, commandId,
              duration: const Duration(seconds: 5));
          // command
          await meme(event);
        } on CommandException catch (e) {
          await event.respond(normalEmbed(e.message), hidden: e.hidden);
        } catch (e, trace) {
          await fatalCommandErrorResponse(event, e, trace);
        }
      });

// final cryptoCommand =
//     SlashCommandBuilder('crypto', 'Commands related to crypto', [
//   CommandOptionBuilder(
//       CommandOptionType.subCommand, 'price', 'Check price of a coin',
//       options: [symbolArgCryptoPrice])
//     ..preRegistration()
//     ..registerHandler((event) async {
//       try {
//         const commandId = '1005';
//         // custom checks
//         await commandCooldownCheck(event, commandId,
//             duration: const Duration(seconds: 20));
//         // command
//         await cryptoPrice(event);
//       } on CommandException catch (e) {
//         await event.respond(normalEmbed(e.message), hidden: e.hidden);
//       } catch (e, trace) {
//         await fatalErrorResponse(event, e, trace);
//       }
//     })
// ]);

final spaceCommand = SlashCommandBuilder('space', 'Commands related to space', [
  CommandOptionBuilder(
    CommandOptionType.subCommand,
    'apod',
    'Astronomy picture of the day',
  )
    ..preRegistration()
    ..registerHandler((event) async {
      try {
        const commandId = '1006';
        // custom checks
        await commandCooldownCheck(event, commandId,
            duration: const Duration(hours: 1));
        // command
        await astroPicOfTheDay(event);
      } on CommandException catch (e) {
        await event.respond(normalEmbed(e.message), hidden: e.hidden);
      } catch (e, trace) {
        await fatalCommandErrorResponse(event, e, trace);
      }
    })
]);

/*
 * Leaderboard management commands
 */

final addPointsCommand = SlashCommandBuilder(
    'addpoints',
    'Add points to the mentioned user(s)',
    [pointsArgAddPoints, usersArgAddPoints])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1007';
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // global check
      await globalCommandCheck(event);
      // custom checks
      await pointGiverRoleCheck(event, configDoc);
      // command
      await addPoints(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

final removePointsCommand = SlashCommandBuilder(
    'removepoints',
    'Remove points from the mentioned user(s)',
    [pointsArgRemovePoints, usersArgRemovePoints])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1008';
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // global check
      await globalCommandCheck(event);
      // custom checks
      await pointGiverRoleCheck(event, configDoc);
      // command
      await removePoints(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

final clearPointsCommand = SlashCommandBuilder('clearpoints',
    'Clear points from the mentioned user(s)', [usersArgClearPoints])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1009';
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // global check
      await globalCommandCheck(event);
      // custom checks
      await pointGiverRoleCheck(event, configDoc);
      // command
      await clearPoints(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

/*
 * Moderation commands
 */

final warnCommand =
    SlashCommandBuilder('warn', 'Warn a user', [userArgWarn, reasonArgWarn])
      ..preRegistration()
      ..registerHandler((event) async {
        try {
          // const commandId = '1010';
          // prerequisites
          final guildId = event.interaction.guild!.id.toString();
          final configDoc = await getGuildConfig(guildId);
          // global check
          await globalCommandCheck(event, isPremium: true);
          // custom checks
          await modRoleCheck(event, configDoc);
          // command
          await warn(event, configDoc);
        } on CommandException catch (e) {
          await event.respond(normalEmbed(e.message), hidden: e.hidden);
        } catch (e, trace) {
          await fatalCommandErrorResponse(event, e, trace);
        }
      });

final removeWarningCommand = SlashCommandBuilder('removewarning',
    'Remove a warning from a user', [userArgRemoveWarning, idArgRemoveWarning])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1011';
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // global check
      await globalCommandCheck(event, isPremium: true);
      // custom checks
      await modRoleCheck(event, configDoc);
      // command
      await removeWarning(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

final clearWarningsCommand = SlashCommandBuilder(
    'clearwarnings', 'Clears all warnings from a user', [userArgClearWarnings])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1012';
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // global check
      await globalCommandCheck(event, isPremium: true);
      // custom checks
      await modRoleCheck(event, configDoc);
      // command
      await clearWarnings(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

final muteCommand = SlashCommandBuilder(
    'mute',
    'Mutes user until specified duration ends | '
        'Utilizes discord native timeout',
    [userArgMute, timeoutUntilArgMute, reasonArgMute])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1013';
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // global check
      await globalCommandCheck(event);
      // custom checks
      await modRoleCheck(event, configDoc);
      // command
      await mute(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

final unmuteCommand = SlashCommandBuilder(
    'unmute',
    'Unmutes user | Utilizes discord native timeout',
    [userArgUnmute, reasonArgUnmute])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1014';
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // global check
      await globalCommandCheck(event);
      // custom checks
      await modRoleCheck(event, configDoc);
      // command
      await unmute(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

// final banCommand = SlashCommandBuilder('ban', 'Bans a user from the server',
//     [userArgBan, reasonArgBan, delMsgDaysArgBan])
//   ..preRegistration()
//   ..registerHandler((event) async {
//     try {
//       // const commandId = '1015';
//       // global check
//       await globalCommandCheck(event);
//       // prerequisites
//       final guildId = event.interaction.guild!.id.toString();
//       final configDoc = await getGuildConfig(guildId);
//       // custom checks
//       await modRoleCheck(event, configDoc);
//       // command
//       // await ban(event, configDoc);
//     } on CommandException catch (e) {
//       await event.respond(normalEmbed(e.message), hidden: e.hidden);
//     } catch (e, trace) {
//       await fatalErrorResponse(event, e, trace);
//     }
//   });

final unbanCommand = SlashCommandBuilder(
    'unban', 'Unbans a user from the server', [idArgUnBan, reasonArgUnBan])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      // const commandId = '1016';
      // global check
      await globalCommandCheck(event);
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // custom checks
      await modRoleCheck(event, configDoc);
      // command
      await unban(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

// final kickCommand = SlashCommandBuilder(
//     'kick', 'Kicks a user from the server', [userArgKick, reasonArgKick])
//   ..preRegistration()
//   ..registerHandler((event) async {
//     try {
//       // const commandId = '1017';
//       // global check
//       await globalCommandCheck(event);
//       // prerequisites
//       final guildId = event.interaction.guild!.id.toString();
//       final configDoc = await getGuildConfig(guildId);
//       // custom checks
//       await modRoleCheck(event, configDoc);
//       // command
//       await kick(event, configDoc);
//     } on CommandException catch (e) {
//       await event.respond(normalEmbed(e.message), hidden: e.hidden);
//     } catch (e, trace) {
//       await fatalErrorResponse(event, e, trace);
//     }
//   });

final purgeCommand = SlashCommandBuilder('purge',
    'Purges said amount of messages from channel', [purgeAmountArgPurge])
  ..preRegistration()
  ..registerHandler((event) async {
    try {
      const commandId = '1018';
      // global check
      await globalCommandCheck(event);
      // custom checks
      await commandCooldownCheck(event, commandId,
          duration: const Duration(seconds: 5));
      // prerequisites
      final guildId = event.interaction.guild!.id.toString();
      final configDoc = await getGuildConfig(guildId);
      // custom checks
      await modRoleCheck(event, configDoc);
      // command
      await purge(event, configDoc);
    } on CommandException catch (e) {
      await event.respond(normalEmbed(e.message), hidden: e.hidden);
    } catch (e, trace) {
      await fatalCommandErrorResponse(event, e, trace);
    }
  });

/*
 * Server config commands
 */

final configCommand =
    SlashCommandBuilder('config', 'All commands related to bot config', [
  // set point log channel
  CommandOptionBuilder(CommandOptionType.subCommand, 'set-point-log-channel',
      'Set mentioned channel to log changes in leaderboard',
      options: [channelArgSetPointLogChannel])
    ..preRegistration()
    ..registerHandler((event) async {
      try {
        // const commandId = '1019';
        // global check
        await globalCommandCheck(event);
        // prerequisites
        final guildId = event.interaction.guild!.id.toString();
        final configDoc = await getGuildConfig(guildId);
        // custom checks
        await guildManagerCheck(event, configDoc);
        // command
        await setPointLogChannel(event, configDoc);
      } on CommandException catch (e) {
        await event.respond(normalEmbed(e.message), hidden: e.hidden);
      } catch (e, trace) {
        await fatalCommandErrorResponse(event, e, trace);
      }
    }),
  // set bot log channel
  CommandOptionBuilder(CommandOptionType.subCommand, 'set-bot-log-channel',
      'Set mentioned channel to log important bot usage messages',
      options: [channelArgSetBotLogChannel])
    ..preRegistration()
    ..registerHandler((event) async {
      try {
        // const commandId = '1020';
        // global check
        await globalCommandCheck(event);
        // prerequisites
        final guildId = event.interaction.guild!.id.toString();
        final configDoc = await getGuildConfig(guildId);
        // custom checks
        await guildManagerCheck(event, configDoc);
        // command
        await setBotLogChannel(event, configDoc);
      } on CommandException catch (e) {
        await event.respond(normalEmbed(e.message), hidden: e.hidden);
      } catch (e, trace) {
        await fatalCommandErrorResponse(event, e, trace);
      }
    }),
  // set ban on warns
  CommandOptionBuilder(CommandOptionType.subCommand, 'set-ban-on-warns',
      'Set ban on warns to ban users upon specific amount of warnings',
      options: [amountArgSetBanOnWarns])
    ..preRegistration()
    ..registerHandler((event) async {
      try {
        // const commandId = '1021';
        // global check
        await globalCommandCheck(event, isPremium: true);
        // prerequisites
        final guildId = event.interaction.guild!.id.toString();
        final configDoc = await getGuildConfig(guildId);
        // custom checks
        await guildManagerCheck(event, configDoc);
        // command
        await setBanOnWarns(event, configDoc);
      } on CommandException catch (e) {
        await event.respond(normalEmbed(e.message), hidden: e.hidden);
      } catch (e, trace) {
        await fatalCommandErrorResponse(event, e, trace);
      }
    }),
  // set point giver role
  CommandOptionBuilder(CommandOptionType.subCommand, 'set-point-giver-role',
      'Allow making changes to leaderboard to this role',
      options: [roleArgSetPointGiverRole])
    ..preRegistration()
    ..registerHandler((event) async {
      try {
        // const commandId = '1022';
        // global check
        await globalCommandCheck(event);
        // prerequisites
        final guildId = event.interaction.guild!.id.toString();
        final configDoc = await getGuildConfig(guildId);
        // custom checks
        await guildManagerCheck(event, configDoc);
        // command
        await setPointGiverRole(event, configDoc);
      } on CommandException catch (e) {
        await event.respond(normalEmbed(e.message), hidden: e.hidden);
      } catch (e, trace) {
        await fatalCommandErrorResponse(event, e, trace);
      }
    }),
  // set mod role
  CommandOptionBuilder(CommandOptionType.subCommand, 'set-mod-role',
      'Allow usage of moderation commands to this role',
      options: [roleArgSetModRole])
    ..preRegistration()
    ..registerHandler((event) async {
      try {
        // const commandId = '1023';
        // global check
        await globalCommandCheck(event);
        // prerequisites
        final guildId = event.interaction.guild!.id.toString();
        final configDoc = await getGuildConfig(guildId);
        // custom checks
        await guildManagerCheck(event, configDoc);
        // command
        await setModRole(event, configDoc);
      } on CommandException catch (e) {
        await event.respond(normalEmbed(e.message), hidden: e.hidden);
      } catch (e, trace) {
        await fatalCommandErrorResponse(event, e, trace);
      }
    }),
]);
