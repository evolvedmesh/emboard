import 'dart:async';
import 'dart:convert';

import 'package:args/args.dart';
import 'package:jaguar/http/http.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId, Db;
import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import 'blueprints/custom_embed_builder.dart';
import 'blueprints/embed.dart';
import 'blueprints/guild_config_col.dart';
import 'blueprints/points_col.dart';
import 'command_checks.dart';
import 'constants.dart';
import 'db_api/points.dart';
import 'db_api/premium_guilds.dart';
import 'globals.dart';

typedef Json = Map<String, Object?>;

String oidFromJson(dynamic rawId) => (rawId as ObjectId).$oid;
String snowflakeToJson(Snowflake id) => id.toString();
Snowflake snowflakeFromJson(String id) => id.toSnowflake();

MessageBuilder normalEmbed(String reply) {
  return MessageBuilder.embed(EmbedBuilder()..description = reply);
}

MessageBuilder createEmbed(CustomEmbedBuilder embed) {
  return MessageBuilder.embed(embed);
}

List<Snowflake> extractIdsFromMentions(String string) {
  final ids = List<Snowflake>.empty(growable: true);
  RegExp(r'<@([0-9]+?)>', multiLine: true, unicode: true)
      .allMatches(string)
      .forEach((elem) {
    ids.add(Snowflake(elem.group(1)));
  });
  return ids;
}

bool isNumeric(String? s) {
  if (s == null) {
    return false;
  }
  return BigInt.tryParse(s) != null;
}

bool isWholeNum(BigInt n) {
  return n % BigInt.one == BigInt.zero;
}

/// Log an activity to said channel
Future<void> logActivity(ISlashCommandInteractionEvent event,
    Snowflake channelId, String logStr) async {
  final embed = await CustomEmbedBuilder.builder(event.interaction.guild!.id)
    ..description = logStr;
  try {
    await event.client.httpEndpoints.sendMessage(channelId, createEmbed(embed));
  } catch (e) {
    pass();
  }
}

/// Wait for an event: `Stream<T>`
Future<T> waitFor<T>(
  Stream<T> event,
  Duration timeout,
  bool Function(T event) check,
) {
  return event.where(check).timeout(timeout).first;
}

/// Empty pass
void pass() {}

/// Wrapper around Nyxx `IMember.ban`
///
/// Additionally logs the ban activity
Future<void> banWrapper(
    ISlashCommandInteractionEvent event,
    GuildConfigDoc configDoc,
    IMember toBeBanned,
    String reason,
    int delMsgDays) async {
  final pms = event.interaction.memberAuthorPermissions!;
  if (pms.banMembers) {
    await toBeBanned.ban(
        reason: reason, auditReason: reason, deleteMessageDays: delMsgDays);
    await event.respond(normalEmbed('Banned ${toBeBanned.mention} !'));
    await logActivity(
        event,
        configDoc.botLogChan,
        '${event.interaction.userAuthor!.mention} '
        '**banned** ${toBeBanned.mention} | '
        'Reason: **$reason**');
  } else {
    await event.respond(normalEmbed(noPermsString), hidden: true);
  }
}

/// Wrapper around Nyxx `IMember.unban`
///
/// Additionally logs the unban activity
Future<void> unbanWrapper(
    ISlashCommandInteractionEvent event,
    GuildConfigDoc configDoc,
    IGuild guild,
    Snowflake moderator,
    Snowflake toBeUnBanned,
    String reason) async {
  final pms = event.interaction.memberAuthorPermissions!;
  if (pms.banMembers) {
    await guild.unban(toBeUnBanned);
    await event.respond(normalEmbed('Unbanned <@${toBeUnBanned.id}> !'));
    await logActivity(
        event,
        configDoc.botLogChan,
        '<@${moderator.id}> **unbanned** <@${toBeUnBanned.id}> | '
        'Reason: **$reason**');
  } else {
    await event.respond(normalEmbed(noPermsString), hidden: true);
  }
}

/// Wrapper around discord native timeout - mute
@Deprecated('Deprecated in favor of discord\'s in-built command')
Future<void> muteWrapper(
    ISlashCommandInteractionEvent event,
    GuildConfigDoc configDoc,
    Snowflake moderator,
    Snowflake toBeMuted,
    DateTime timeoutUntil,
    String timeoutDurationReadable,
    String reason) async {
  final guildId = event.interaction.guild!.id;
  await event.client.httpEndpoints.editGuildMember(guildId, toBeMuted,
      builder: MemberBuilder()..timeoutUntil = timeoutUntil);
  await logActivity(
      event,
      configDoc.botLogChan,
      '<@${moderator.id}> **muted** <@${toBeMuted.id}> '
      'until **$timeoutDurationReadable**');
}

/// Wrapper around discord native timeout - unmute
Future<void> unmuteWrapper(
    ISlashCommandInteractionEvent event,
    GuildConfigDoc configDoc,
    Snowflake moderator,
    Snowflake toBeUnMuted,
    String reason) async {
  final guildId = event.interaction.guild!.id;
  await event.client.httpEndpoints.editGuildMember(guildId, toBeUnMuted,
      builder: MemberBuilder()..timeoutUntil = null);
  await logActivity(event, configDoc.botLogChan,
      '<@${moderator.id}> **unmuted** <@${toBeUnMuted.id}>');
}

extension IterableUtils<T> on Iterable<T> {
  /// Find a single element in an iterable
  ///
  /// *returns `null` if element was not found*
  T? findOne(bool Function(T element) test) {
    for (final item in this) {
      if (test(item)) {
        return item;
      }
    }
    return null;
  }
}

/// Create an async task that runs after specified duration
Future<void> timedTaskAsync(Duration duration, Function task) async {
  await sleep(duration);
  await task();
}

/// Pauses execution of code block until specified duration
Future<void> sleep(Duration duration) {
  return Future.delayed(duration);
}

/// Run async task every specified duration
Future<void> loopTaskAsync(
    Duration duration, void Function(Timer) callback) async {
  Timer.periodic(duration, callback);
}

/// Turns `Duration` to readable timer type string
String readableDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  final twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
  final twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
  final finalString =
      '${twoDigits(duration.inHours)}h${twoDigitMinutes}m${twoDigitSeconds}s';
  if (finalString.startsWith('00h00m')) {
    return finalString.replaceAll('00h00m', '');
  } else if (finalString.startsWith('00h')) {
    return finalString.replaceAll('00h', '');
  }
  return finalString;
}

/// Convert a string duration ('1s' | '2m' | '3h' | '4d') to a `Duration` object
///
/// Optionally throw a `CommandExecption`
Duration convStrDuration(String strDuration, {bool throwCmdExeption = false}) {
  final rgx = RegExp(r'[0-9]+[s|m|h|d]{1}');
  final matched = rgx.stringMatch(strDuration.trim())!;
  if (matched != strDuration) {
    if (throwCmdExeption) {
      throw CommandException(
          message: 'Invalid duration!, Please enter a valid duration');
    } else {
      Exception('invalid string duration');
    }
  }
  var dur = const Duration();
  final n = int.parse(matched.substring(0, matched.length - 1));
  if (matched.endsWith('s')) {
    dur = Duration(seconds: n);
  } else if (matched.endsWith('m')) {
    dur = Duration(minutes: n);
  } else if (matched.endsWith('h')) {
    dur = Duration(hours: n);
  } else if (matched.endsWith('d')) {
    dur = Duration(days: n);
  }

  if (dur.inMilliseconds > dayInMs * 28) {
    throw CommandException(
        message: 'Cannot mute a user any longer than 28 days!');
  }

  return dur;
}

/// Jaguar 200: OK response
StringResponse res200() {
  return Response.json(<String, dynamic>{}, statusCode: 200);
}

/// Jaguar 404: NotFound response
StringResponse res400() {
  return Response.json(<String, dynamic>{}, statusCode: 400);
}

/// Jaguar 401: Unauthorized response
StringResponse res401() {
  return Response.json(<String, dynamic>{}, statusCode: 401);
}

/// Jaguar 403: Forbidden response
StringResponse res403() {
  return Response.json(<String, dynamic>{}, statusCode: 403);
}

/// Jaguar 404: NotFound response
StringResponse res404() {
  return Response.json(<String, dynamic>{}, statusCode: 404);
}

/// Jaguar 500: Server error response
Future<StringResponse> res500(
    Object error, StackTrace stackTrace, String errorId) async {
  await fataErrorResponse(error, stackTrace, errorId);
  return Response.json(<String, dynamic>{}, statusCode: 500);
}

List<String> convSnowflakeListToStringList(List<Snowflake> toConvert) {
  return toConvert.map((e) => e.toString()).toList();
}

class HttpErrorReqExecException implements Exception {
  final Response Function() responseErrorFunc;
  final String? message;

  HttpErrorReqExecException(this.responseErrorFunc, {this.message});
}

Future<CustomEmbedBuilder> convJsonEmbed(
    Snowflake guildId, DiscordEmbed embedObject) async {
  final embed = await CustomEmbedBuilder.builder(guildId);
  // title
  if (embedObject.title != null) {
    if (embedObject.title!.length > 256) {
      throw MiddlewareException(
          message: 'Title should not be > 256 chars', statusCode: 400);
    }
    embed.title = embedObject.title;
  }
  // title url
  embed.url = embedObject.url;
  // description
  if (embedObject.description != null) {
    if (embedObject.description!.length > 2048) {
      throw MiddlewareException(
          message: 'Description should not be > 2048 chars', statusCode: 400);
    }
    embed.description = embedObject.description;
  } else {
    embed.description = '';
  }
  // color
  if (embedObject.color != null) {
    embed.color = DiscordColor.fromHexString(embedObject.color!);
  } else {
    embed.color = DiscordColor.fromHexString('2A2D32');
  }
  // thumbnail
  if (embedObject.thumbnail == null) {
    embed.thumbnailUrl = null;
  } else {
    embed.thumbnailUrl = embedObject.thumbnail!.url;
  }
  // image
  if (embedObject.image == null) {
    embed.imageUrl = null;
  } else {
    embed.imageUrl = embedObject.image!.url;
  }
  // fields
  if (embedObject.fields != null) {
    if (embedObject.fields!.isNotEmpty) {
      for (final field in embedObject.fields!) {
        if (field.name.length > 256) {
          throw MiddlewareException(
              message: 'Field name should not be > 256 chars', statusCode: 400);
        }
        if (field.value.length > 2048) {
          throw MiddlewareException(
              message: 'Field value should not be > 2048 chars',
              statusCode: 400);
        }
        embed.addField(
            name: field.name, content: field.value, inline: field.inline);
      }
    }
  }
  return embed;
}

/// Return closest `Roprole` whose points being compared
/// is greater than the `BigInt` being compared to but also less than
/// the object at next index
Roprole? cagt(List<Roprole> list, BigInt compare) {
  for (var i = 0; i < list.length; i++) {
    final p = BigInt.parse(list[i].points);
    try {
      if ((compare >= p) && (compare < BigInt.parse(list[i + 1].points))) {
        return list[i];
      } else {
        continue;
      }
    } catch (e) {
      return list[i];
    }
  }
  return null;
}

ArgParser argParser() {
  final parser = ArgParser();
  parser.addOption('dart-env');
  return parser;
}

/// Wrap a string in cyan color to view on console
String cyanStr(String str) {
  return '\x1b[36m$str\x1b[0m';
}

void _addToCommandAmount() {
  Globals.commandAmount += 1;
}

Future<void> fataErrorResponse(
    Object error, StackTrace stackTrace, String errorId) async {
  final errString = StringBuffer();
  errString.write('STACK TRACE \n\n $error \n');
  errString.write(stackTrace.toString());
  final bytes = utf8.encode(errString.toString());
  final discAttachment =
      AttachmentBuilder.bytes(bytes, 'stack_trace_$errorId.txt');
  final report = MessageBuilder.content('Error report | ID:$errorId');
  report.addAttachment(discAttachment);
  try {
    await Globals.bot.httpEndpoints
        .sendMessage(errReportChannel.toSnowflake(), report);
  } catch (e) {
    pass();
  }
}

/// Logic function wrapper for role on point feature
Future<void> roleOnPointLogic(GuildConfigDoc configDoc, Snowflake guildId,
    IGuild guildObj, List<IMember> users) async {
  final preemGuild = await getPremiumGuild(guildId);
  if (preemGuild != null) {
    if (configDoc.roproles != null) {
      final addedUsers = List<PointsDoc>.empty(growable: true);
      for (var i = 0; i < users.length; i++) {
        final doc = await getPoints(guildId.toString(), users[i].id.toString());
        addedUsers.add(doc!);
      }

      for (var i = 0; i < addedUsers.length; i++) {
        final roleToAdd = cagt(configDoc.roproles!, addedUsers[i].points);
        if (roleToAdd != null) {
          final confirmRole = guildObj.roles.values
              .toList()
              .findOne((element) => element.id == roleToAdd.id);
          if (confirmRole != null) {
            await users[i].addRole(confirmRole.id.toSnowflakeEntity(),
                auditReason: 'User reached an award point');
            // remove existing rop roles
            for (final item in configDoc.roproles!) {
              if (item.id == confirmRole.id) continue;
              await users[i].removeRole(item.id.toSnowflakeEntity(),
                  auditReason: 'Stale reward role');
            }
          }
        }
      }
    }
  }
}

/// Every interface for bot will go through this check before
/// giving over to implementation
Future<void> botInterfaceCheckHandler(Db db) async {
  // db connection check
  await handleDbReconnection(db);
}

/// Databse connection handler
///
/// Reconnect db if closed
Future<void> handleDbReconnection(Db db) async {
  if (db.isConnected) {
    return;
  }

  print('Reconnecting database...');
  await db.close();
  await db.open();
  print('Reconnected !!');
}

/**
 * Extensions
 */
///

extension SlashCommandBuilderUtils on SlashCommandBuilder {
  void preRegistration() {
    _addToCommandAmount();
  }
}

extension CommandOptionBuilderUtils on CommandOptionBuilder {
  void preRegistration() {
    _addToCommandAmount();
  }
}

/**
 * Objects
 */

/// Custom exception for API middleware
///
/// `statusCode` is `500` by default
class MiddlewareException implements Exception {
  final String message;
  final int statusCode;

  MiddlewareException({this.message = '', this.statusCode = 500});
}
