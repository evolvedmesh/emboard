import 'package:json_annotation/json_annotation.dart';
import 'package:nyxx/nyxx.dart';

import '../utils.dart';

part 'warnings_col.g.dart';

@JsonSerializable()
class WarningsDoc {
  @JsonKey(name: '_id', fromJson: oidFromJson)
  final String oid;

  @JsonKey(toJson: snowflakeToJson, fromJson: snowflakeFromJson)
  final Snowflake guildId;

  @JsonKey(toJson: snowflakeToJson, fromJson: snowflakeFromJson)
  final Snowflake discordId;
  final List<Warn> warnings;

  WarningsDoc(this.oid, this.guildId, this.discordId, this.warnings);

  static WarningsDoc? fromJson(Json? json) {
    return json != null ? _$WarningsDocFromJson(json) : null;
  }
}

@JsonSerializable()
class Warn {
  /// warning id
  final String id;

  /// Moderator Snowflake who issued warning
  @JsonKey(
    name: 'moderator',
    toJson: snowflakeToJson,
    fromJson: snowflakeFromJson,
  )
  final Snowflake moderatorId;

  /// Reason for warning
  final String reason;

  Warn(this.id, this.moderatorId, this.reason);

  factory Warn.fromJson(Json json) => _$WarnFromJson(json);
}
