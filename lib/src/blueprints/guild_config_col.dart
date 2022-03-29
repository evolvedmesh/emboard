import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

class GuildConfigDoc {
  final String oid;
  final Snowflake guildId;
  final Snowflake pointLogChan;
  final Snowflake botLogChan;
  final int banOnWarns;
  final Snowflake pointGiverRole;
  final Snowflake modRole;
  final List<Roprole>? roproles;

  GuildConfigDoc(this.oid, this.guildId, this.pointLogChan, this.botLogChan,
      this.banOnWarns, this.pointGiverRole, this.modRole,
      {this.roproles});

  static GuildConfigDoc? fromJson(Map<String, dynamic>? data) {
    if (data == null) return null;
    final rproles = <Roprole>[];
    if (data['roproles'] != null) {
      for (final element in data['roproles'] as List<dynamic>) {
        rproles.add(Roprole.fromJson(element));
      }
    }
    return GuildConfigDoc(
        (data['_id'] as ObjectId).$oid,
        (data['guildId'] as String).toSnowflake(),
        (data['pointlogchan'] as String).toSnowflake(),
        (data['botlogchan'] as String).toSnowflake(),
        data['banonwarns'] as int,
        (data['pointgiverrole'] as String).toSnowflake(),
        (data['modrole'] as String).toSnowflake(),
        roproles: data['roproles'] == null ? null : rproles);
  }

  /// Return `Map<String, dynamic>` representation of `this`
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      '_id': oid,
      'guildId': guildId.toString(),
      'pointlogchan': pointLogChan.toString(),
      'botlogchan': botLogChan.toString(),
      'banonwarns': banOnWarns,
      'pointgiverrole': pointGiverRole.toString(),
      'modrole': modRole.toString(),
    };
  }
}

class Roprole {
  /// Role id Snowflake
  final Snowflake id;

  /// The points that this reward should be rewarded on
  final String points;

  Roprole(this.id, this.points);

  factory Roprole.fromJson(dynamic data) {
    return Roprole(
        (data['id'] as String).toSnowflake(), data['points'] as String);
  }
}
