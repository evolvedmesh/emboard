import 'package:jaguar/http/http.dart';
import 'package:nanoid/async.dart';
import 'package:nyxx/nyxx.dart';

import '../../blueprints/embed.dart';
import '../../globals.dart';
import '../../utils.dart';

Future<Response> sendEmbedEndpoint(Context ctx) async {
  final body = await ctx.bodyAsJsonMap() as Json;
  final bodyAsObject = ApiEmbed.fromJson(body);
  try {
    final embed =
        await convJsonEmbed(bodyAsObject.guildId, bodyAsObject.payload);
    final guildChannels = Globals.bot.guilds.values.first.channels.toList();
    final channel =
        guildChannels.findOne((guild) => guild.id == bodyAsObject.channelId)
            as ITextChannel?;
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
