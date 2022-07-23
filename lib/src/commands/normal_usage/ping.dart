import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../globals.dart';
import '../../utils.dart';

/// Command that replies with bot latency
Future<void> ping(ISlashCommandInteractionEvent event) async {
  var latency = 0;

  if (event.interaction.guild != null) {
    latency = Globals.bot.shardManager.shards
        .firstWhere(
            (shard) => shard.guilds.contains(event.interaction.guild!.id))
        .gatewayLatency
        .inMilliseconds;
  } else {
    latency =
        Globals.bot.shardManager.shards.first.gatewayLatency.inMilliseconds;
  }

  await event.respond(normalEmbed('**$latency**ms'));
}
