import 'package:nyxx/nyxx.dart';

import 'db_api/guild_config.dart';

void onReady(IReadyEvent event) {
  print('HighElonChill');
}

Future<void> onGuildJoin(IGuildCreateEvent event) async {
  final guildId = event.guild.id.id.toString();
  await addGuildConfig(guildId);
}
