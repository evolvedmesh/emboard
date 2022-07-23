import 'package:jaguar/http/http.dart';
import 'package:nanoid/async.dart';
import 'package:nyxx/nyxx.dart';

import '../../globals.dart';
import '../../utils.dart';

Future<Response> sendEmbedEndpoint(Context ctx) async {
  final body = await ctx.bodyAsJsonMap();
  final channelId = body['payload']['channel'] as String;
  final mapEmbed = body['payload']['embed'] as Json;
  final guildId = (body['payload']['guild'] as String).toSnowflake();
  try {
    final embed = await convJsonEmbed(guildId, mapEmbed);
    final guildChannels = Globals.bot.guilds.values.first.channels.toList();
    final channel = guildChannels
        .findOne((guild) => guild.id.toString() == channelId) as ITextChannel?;
    if (channel == null) {
      return res400();
    }
    try {
      await channel.sendMessage(createEmbed(embed));
      return res200();
    } catch (e, trace) {
      return res500(e, trace, await nanoid());
    }
  } on HttpErrorReqExecException catch (e) {
    return e.responseErrorFunc();
  } catch (e, trace) {
    await fataErrorResponse(e, trace, await nanoid());
    return res500(e, trace, await nanoid());
  }
}
