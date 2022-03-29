import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

class WarningsDoc {
  final String oid;
  final Snowflake guildId;
  final Snowflake discordId;
  final List<Warn> warnings;

  WarningsDoc(this.oid, this.guildId, this.discordId, this.warnings);

  static WarningsDoc? fromJson(Map<String, dynamic>? data) {
    if (data == null) return null;
    final wnsList = data['warnings'] as List<dynamic>;
    return WarningsDoc(
        (data['_id'] as ObjectId).$oid,
        (data['guildId'] as String).toSnowflake(),
        (data['discordId'] as String).toSnowflake(),
        wnsList.map(Warn.fromJson).toList());
  }
}

class Warn {
  /// warning id
  final String id;

  /// Moderator Snowflake who issued warning
  final Snowflake moderatorId;

  /// Reason for warning
  final String reason;

  Warn(this.id, this.moderatorId, this.reason);

  static Warn fromJson(dynamic data) {
    return Warn(data['id'] as String,
        (data['moderator'] as String).toSnowflake(), data['reason'] as String);
  }
}
