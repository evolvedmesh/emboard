import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/guild_config_col.dart';
import '../../constants.dart';
import '../../db_api/guild_config.dart';
import '../../utils.dart';

/// Command that sets ban on warns
///
/// - *This command is guild only*
Future<void> setBanOnWarns(
    ISlashCommandInteractionEvent event, GuildConfigDoc? configDoc) async {
  // args
  final amount = event.getArg('amount').value as int;
  // checks
  if ((amount > 100) || (amount < 0)) {
    await event.respond(normalEmbed('Invalid amount! | '
        'Pls enter an amount above less than `100` and above `0`'));
    return;
  }
  // implementation
  final guildId = event.interaction.guild!.id.toString();
  await editBanOnWarns(guildId, amount);
  await event.respond(normalEmbed('$successEmoji | ban on warns changed!'));
  // log
  await logActivity(
      event,
      configDoc!.botLogChan,
      '${event.interaction.userAuthor!.mention} '
      'set ban on warns amount to: `$amount`');
}

/*
 * Args for command 
 */

/// Amount arg for `setBanOnWarns` command
///
/// - *This arg is required*
final amountArgSetBanOnWarns = CommandOptionBuilder(
    CommandOptionType.integer, 'amount', 'Type in amount for ban on warns',
    required: true);
