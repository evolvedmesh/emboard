import 'package:json_annotation/json_annotation.dart';
import 'package:nyxx/nyxx.dart';

import '../utils.dart';

part 'points_col.g.dart';

@JsonSerializable()
class PointsDoc {
  @JsonKey(name: '_id', fromJson: oidFromJson)
  final String oid;

  @JsonKey(toJson: snowflakeToJson, fromJson: snowflakeFromJson)
  final Snowflake guildId;

  @JsonKey(toJson: snowflakeToJson, fromJson: snowflakeFromJson)
  final Snowflake discordId;

  final BigInt points;

  PointsDoc(this.oid, this.guildId, this.discordId, this.points);

  static PointsDoc? fromJson(Json? json) {
    return json != null ? _$PointsDocFromJson(json) : null;
  }
}
