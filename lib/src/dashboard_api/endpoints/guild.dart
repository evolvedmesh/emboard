import 'package:jaguar/http/http.dart';
import 'package:nyxx/nyxx.dart';

import '../../db_api/guild_config.dart';
import '../../globals.dart';
import '../../utils.dart';

Future<Response> guildEndpoint(Context ctx) async {
  final guildId = ctx.pathParams.get('guildId');
  if (guildId == null) {
    return res400();
  }

  final guild = Globals.bot.guilds.values
      .findOne((item) => item.id.toString() == guildId);
  if (guild == null) {
    return res404();
  }

  final txtChannels = List<Map<String, dynamic>>.empty(growable: true);
  final vcChannels = List<Map<String, dynamic>>.empty(growable: true);
  guild.channels.forEach((element) {
    if (element.channelType == ChannelType.text) {
      txtChannels.add(
          <String, dynamic>{'id': element.id.toString(), 'name': element.name});
    } else if (element.channelType == ChannelType.voice) {
      vcChannels.add(
          <String, dynamic>{'id': element.id.toString(), 'name': element.name});
    }
  });
  final roles = List<Map<String, dynamic>>.empty(growable: true);
  guild.roles.forEach((p0, p1) {
    roles.add(<String, dynamic>{'id': p1.id.toString(), 'name': p1.name});
  });

  final guildInfo = <String, dynamic>{
    'id': guildId,
    'name': guild.name,
    'icon': guild.iconURL(size: 256),
    'premiumSubscriptionCount': guild.premiumSubscriptionCount,
    'textChannels': txtChannels,
    'voiceChannels': vcChannels,
    'roles': roles
  };

  await getGuildConfig(guildId);

  return Response.json(guildInfo);
}
