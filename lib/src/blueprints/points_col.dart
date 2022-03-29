import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

class PointsDoc {
  final String oid;
  final Snowflake guildId;
  final Snowflake discordId;
  final BigInt points;

  PointsDoc(this.oid, this.guildId, this.discordId, this.points);

  static PointsDoc? fromJson(Map<String, dynamic>? data) {
    if (data == null) return null;
    return PointsDoc(
        (data['_id'] as ObjectId).$oid,
        (data['guildId'] as String).toSnowflake(),
        (data['discordId'] as String).toSnowflake(),
        BigInt.parse(data['points'] as String));
  }
}
