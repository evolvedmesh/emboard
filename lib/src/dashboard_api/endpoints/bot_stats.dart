import 'package:jaguar/http/http.dart';

import '../../globals.dart';
import '../../utils.dart';

Future<Response> botStatsEndpoint(Context ctx) async {
  final shardInfoList = List<Map<String, dynamic>>.empty(growable: true);
  final shards = Globals.bot.shardManager.shards;
  for (var i = 0; i < shards.length; i++) {
    final shard = shards.elementAt(i);
    shardInfoList.add(<String, dynamic>{
      'shard': i,
      'isConnected': shard.connected,
      'latency': shard.gatewayLatency.inMilliseconds,
      'guilds': convSnowflakeListToStringList(shard.guilds)
    });
  }
  return Response.json(shardInfoList);
}
