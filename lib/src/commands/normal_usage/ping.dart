import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../globals.dart';
import '../../utils.dart';

/// Command that replies with bot latency
Future<void> ping(ISlashCommandInteractionEvent event) async {
  var latency = 0;

  // final geh = ((await event.interaction.guild!.getOrDownload()).client
  //         as INyxxWebsocket)
  //     .shardManager
  //     .shards
  //     .firstWhere(
  //         (_shard) => _shard.guilds.contains(event.interaction.guild!.id));

  // print(geh.gatewayLatency);

  if (event.interaction.guild != null) {
    // TODO: wait for fix
    // latency = (await event.interaction.guild!.getOrDownload())
    //     .shard
    //     .gatewayLatency
    //     .inMilliseconds;

    // workaround for above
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
