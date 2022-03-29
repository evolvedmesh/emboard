import 'package:nyxx/nyxx.dart';

import '../constants.dart';
import '../db_api/premium_guilds.dart';

EmbedFooterBuilder _defaultEmbedFooter() {
  return EmbedFooterBuilder()
    ..iconUrl = evolvedMeshLogo
    ..text = patreonUrl;
}

class CustomEmbedBuilder extends EmbedBuilder {
  @override
  final footer = _defaultEmbedFooter();

  /// Return correct embed builder for guild
  static Future<CustomEmbedBuilder> builder(Snowflake guildId) async {
    final preemGuild = await getPremiumGuild(guildId);
    if (preemGuild != null) {
      return PremiumEmbedBuilder();
    } else {
      return CustomEmbedBuilder();
    }
  }
}

class PremiumEmbedBuilder extends CustomEmbedBuilder {
  @override
  final footer = EmbedFooterBuilder();
}
