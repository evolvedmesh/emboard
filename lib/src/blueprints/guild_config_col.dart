import 'package:json_annotation/json_annotation.dart';
import 'package:nyxx/nyxx.dart';

import '../utils.dart';

part 'guild_config_col.g.dart';

@JsonSerializable()
class GuildConfigDoc {
  @JsonKey(name: '_id', fromJson: oidFromJson)
  final String oid;

  @JsonKey(toJson: snowflakeToJson, fromJson: snowflakeFromJson)
  final Snowflake guildId;

  @JsonKey(
    name: 'pointlogchan',
    toJson: snowflakeToJson,
    fromJson: snowflakeFromJson,
  )
  final Snowflake pointLogChan;

  @JsonKey(
    name: 'botlogchan',
    toJson: snowflakeToJson,
    fromJson: snowflakeFromJson,
  )
  final Snowflake botLogChan;

  @JsonKey(name: 'banonwarns')
  final int banOnWarns;

  @JsonKey(
    name: 'pointgiverrole',
    toJson: snowflakeToJson,
    fromJson: snowflakeFromJson,
  )
  final Snowflake pointGiverRole;

  @JsonKey(
    name: 'modrole',
    toJson: snowflakeToJson,
    fromJson: snowflakeFromJson,
  )
  final Snowflake modRole;
  final List<Roprole>? roproles;

  GuildConfigDoc(this.oid, this.guildId, this.pointLogChan, this.botLogChan,
      this.banOnWarns, this.pointGiverRole, this.modRole,
      {this.roproles});

  static GuildConfigDoc? fromJson(Json? json) {
    return json != null ? _$GuildConfigDocFromJson(json) : null;
  }

  /// Return [Json] representation of `this`
  Json toJson() => _$GuildConfigDocToJson(this);
}

@JsonSerializable()
class Roprole {
  /// Role id Snowflake
  @JsonKey(toJson: snowflakeToJson, fromJson: snowflakeFromJson)
  final Snowflake id;

  /// The points that this reward should be rewarded on
  final String points;

  Roprole(this.id, this.points);

  factory Roprole.fromJson(Json json) => _$RoproleFromJson(json);
}
