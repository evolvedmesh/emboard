import 'package:json_annotation/json_annotation.dart';
import 'package:nyxx/nyxx.dart';

import '../utils.dart';

part 'premium_guilds_col.g.dart';

@JsonSerializable()
class PremiumGuildsDoc {
  @JsonKey(name: '_id', fromJson: oidFromJson)
  final String oid;

  @JsonKey(toJson: snowflakeToJson, fromJson: snowflakeFromJson)
  final Snowflake guildId;

  PremiumGuildsDoc(this.oid, this.guildId);

  static PremiumGuildsDoc? fromJson(Json? json) {
    return json != null ? _$PremiumGuildsDocFromJson(json) : null;
  }
}
