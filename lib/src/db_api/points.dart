import 'package:mongo_dart/mongo_dart.dart';
import 'package:nyxx/nyxx.dart';

import '../blueprints/points_col.dart';
import '../globals.dart';

/// Get leaderboard of said server
///
/// *limited to 10 results*
Future<List<PointsDoc?>> getLeaderboard(String guildId) async {
  final res = await Globals.pointsCol
      .find(where
          .eq('guildId', guildId)
          .sortBy('points', descending: true)
          .limit(10))
      .toList();
  return res.map(PointsDoc.fromJson).toList();
}

Future<PointsDoc?> getPoints(String guildId, String discordId) async {
  return PointsDoc.fromJson(await Globals.pointsCol
      .findOne(where.eq('guildId', guildId).eq('discordId', discordId)));
}

Future<void> addPointsToUser(
    String guildId, IMember user, BigInt points) async {
  final discordId = user.id.toString();
  final doc = await getPoints(guildId, discordId);
  if (doc == null) {
    final ins = <String, dynamic>{
      'guildId': guildId,
      'discordId': discordId,
      'points': points.toString(),
      'username': (await user.user.getOrDownload()).tag
    };
    await Globals.pointsCol.insertOne(ins);
  } else {
    if (points == BigInt.zero) {
      await Globals.pointsCol
          .deleteOne(where.eq('guildId', guildId).eq('discordId', discordId));
    } else {
      final calcedPoints = (points + doc.points).toString();
      await Globals.pointsCol.updateOne(
          where.eq('guildId', guildId).eq('discordId', discordId),
          modify.set('points', calcedPoints));
    }
  }
}

Future<void> removePointsFromUser(
    String guildId, IUser user, BigInt points) async {
  final discordId = user.id.toString();
  final doc = await getPoints(guildId, discordId);
  if (doc == null) {
    final pointsToRemove = BigInt.zero - points;
    final ins = <String, dynamic>{
      'guildId': guildId,
      'discordId': discordId,
      'points': pointsToRemove.toString(),
      'username': user.tag
    };
    await Globals.pointsCol.insertOne(ins);
  } else {
    final pointsToRemove = (doc.points - points).toString();
    if (pointsToRemove == '0') {
      await Globals.pointsCol
          .deleteOne(where.eq('guildId', guildId).eq('discordId', discordId));
    } else {
      await Globals.pointsCol.updateOne(
          where.eq('guildId', guildId).eq('discordId', discordId),
          modify.set('points', pointsToRemove));
    }
  }
}

Future<void> clearPointsFromUser(String guildId, String discordId) async {
  await Globals.pointsCol
      .deleteOne(where.eq('guildId', guildId).eq('discordId', discordId));
}
