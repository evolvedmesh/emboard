import 'dart:async';

import 'package:nanoid/async.dart';
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/custom_embed_builder.dart';
import '../../utils.dart';
import '../../db_api/warnings.dart';

/// Command that gets warnings of said user in said guild
///
/// - *This command is guild only*
Future<void> warnings(ISlashCommandInteractionEvent event) async {
  var userId = event.interaction.userAuthor!.id.toString();
  if (event.args.isNotEmpty) {
    userId = event.getArg('user').value as String;
  }
  final guildId = event.interaction.guild!.id.toString();
  final warnDoc = await getWarnings(guildId, userId);

  final warnEmbed = await CustomEmbedBuilder.builder(guildId.toSnowflake());
  if ((warnDoc == null) || (warnDoc.warnings.isEmpty)) {
    warnEmbed.title = '0 Warnings';
    await event.respond(createEmbed(warnEmbed), hidden: true);
  } else {
    // pagination logic
    final outArr = List<String>.empty(growable: true);
    warnDoc.warnings.forEach((warn) {
      outArr.add('**Warn ID** »» `${warn.id}` '
          '\n **Reason** »» ${warn.reason} '
          '\n **Moderator** »» **<@${warn.moderatorId}>** \n ▬▬▬▬▬▬ \n');
    });

    final pages = <int, String>{};
    var content = '0';
    var f = 0;
    var pageNo = 0;

    for (final item in outArr) {
      if (content != '0') {
        content += item;
        f += 1;
      } else {
        content = item;
        f += 1;
      }
      if (f >= 5) {
        pages[pageNo] = content;
        pageNo += 1;
        f = 0;
        content = '0';
      }
    }

    if ((warnDoc.warnings.length % 5) != 0) {
      final modulusList = outArr.reversed
          .toList()
          .getRange(0, warnDoc.warnings.length % 5)
          .toList();
      final modulusPage = pages.length;
      var lastPageStrModel = '0';
      for (final item in modulusList) {
        if (lastPageStrModel != '0') {
          lastPageStrModel += item;
        } else {
          lastPageStrModel = item;
        }
      }
      pages[modulusPage] = lastPageStrModel;
    }

    var currentPage = 0;
    // ignore: unused_local_variable
    var count = 0;

    final warnListEmbed =
        await CustomEmbedBuilder.builder(guildId.toSnowflake());
    warnListEmbed.title =
        '${warnDoc.warnings.length} Warnings | PAGE: 1/${pages.length}';
    warnListEmbed.description = '\n\n ${pages[0]}';

    final warnMsg = ComponentMessageBuilder();
    warnMsg.embeds = [warnListEmbed];

    // page turn logic
    if (pages.length > 1) {
      // buttons
      final prevButtonId = await nanoid(15);
      final nextButtonId = await nanoid(15);
      final warnMsgButtons = ComponentRowBuilder();
      warnMsgButtons.addComponent(ButtonBuilder(
          'Prev', prevButtonId, ButtonStyle.primary,
          disabled: false));
      warnMsgButtons.addComponent(ButtonBuilder(
          'Next', nextButtonId, ButtonStyle.primary,
          disabled: false));
      warnMsg.addComponentRow(warnMsgButtons);
      await event.respond(warnMsg, hidden: true);

      while (true) {
        bool check(IButtonInteractionEvent e) {
          final buttonId = e.interaction.customId;
          if ((buttonId == prevButtonId) || (buttonId == nextButtonId)) {
            if (e.interaction.userAuthor!.id ==
                event.interaction.userAuthor!.id) {
              return true;
            }
          }
          return false;
        }

        try {
          final buttonEvent = await waitFor(
              event.interactions.events.onButtonEvent,
              const Duration(minutes: 2),
              check);
          await buttonEvent.acknowledge();
          final buttonId = buttonEvent.interaction.customId;
          // next turn
          if (buttonId == nextButtonId) {
            if ((currentPage + 1) < pages.length) {
              currentPage += 1;
            }
            // prev turn
          } else if (buttonId == prevButtonId) {
            if (!(currentPage <= 0)) {
              currentPage -= 1;
            }
          }
        } on TimeoutException {
          await event.deleteOriginalResponse();
          return;
        } catch (e) {
          await event.deleteOriginalResponse();
          return;
        }

        if (content != pages[currentPage]) {
          final editedEmbed =
              await CustomEmbedBuilder.builder(guildId.toSnowflake());
          editedEmbed.title =
              '${warnDoc.warnings.length} Warnings | PAGE: ${currentPage + 1}/${pages.length}';
          editedEmbed.description = '\n\n ${pages[currentPage]}';
          await event.editOriginalResponse(createEmbed(editedEmbed));
        }

        count += 1;
      }
    } else {
      await event.respond(warnMsg, hidden: true);
    }
  }
}

/*
 * Args for command 
 */

/// User arg for `warnings` command
///
/// - *This arg is optional*
final userArgWarnings = CommandOptionBuilder(
    CommandOptionType.user, 'user', 'Mention a user to check warnings');
