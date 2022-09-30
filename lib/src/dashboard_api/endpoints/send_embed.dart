import 'package:jaguar/http/http.dart';
import 'package:nanoid/async.dart';

import '../../blueprints/embed.dart';
import '../../globals.dart';
import '../../utils.dart';

Future<Response> sendEmbedEndpoint(Context ctx) async {
  final body = await ctx.bodyAsJsonMap() as Json;
  final bodyAsObject = ApiEmbed.fromJson(body);
  try {
    final embed =
        await convJsonEmbed(bodyAsObject.guildId, bodyAsObject.payload);
    try {
      await Globals.bot.httpEndpoints
          .sendMessage(bodyAsObject.channelId, createEmbed(embed));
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
