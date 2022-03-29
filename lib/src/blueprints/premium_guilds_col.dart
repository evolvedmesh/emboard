import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

class PremiumGuildsDoc {
  final String oid;
  final Snowflake guildId;

  PremiumGuildsDoc(this.oid, this.guildId);

  static PremiumGuildsDoc? fromJson(dynamic data) {
    if (data == null) return null;
    return PremiumGuildsDoc((data['_id'] as ObjectId).$oid,
        (data['guildId'] as String).toSnowflake());
  }
}
