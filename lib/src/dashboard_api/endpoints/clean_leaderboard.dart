import 'package:jaguar/http/http.dart';
import 'package:nyxx/nyxx.dart';
import '../../db_api/points.dart';
import '../../globals.dart';
import '../../utils.dart';

Future<Response> cleanLeaderboard(Context ctx) async {
  final body = await ctx.bodyAsJsonMap() as Json;
  final guildId = body['guildId'] as String;
  print('guildId: $guildId');

  final guildObj = Globals.bot.guilds.values
      .findOne((guild) => guild.id == guildId.toSnowflake());

  final lb = await getLeaderboard(guildId);
  for (final doc in lb) {
    if (doc != null) {
      try {
        await guildObj!.fetchMember(doc.discordId);
      } on IHttpResponseError catch (e) {
        if (e.errorCode == 404) {
          // clean
          print('discordId: ${doc.discordId.toString()}');
          await clearPointsFromUser(guildId, doc.discordId.toString());
        }
      } catch (e) {
        pass();
      }
    }
  }

  return res200();
}
