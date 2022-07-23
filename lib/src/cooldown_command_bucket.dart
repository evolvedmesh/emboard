import 'dart:async';

import 'package:nyxx/nyxx.dart';
import 'package:nyxx_interactions/nyxx_interactions.dart';

import 'utils.dart';

class CommandCooldownBucket {
  final Map<String, BucketCommand> bucket;

  CommandCooldownBucket(this.bucket);

  factory CommandCooldownBucket.createEmptyBucket(int commandAmount) {
    final Map<String, BucketCommand> m = {};
    for (var i = 0; i <= commandAmount; i++) {
      final key = (1000 + i).toString();
      m[key] = BucketCommand(key, List.empty(growable: true));
    }
    return CommandCooldownBucket(m);
  }

  BucketGuildUser? findUser(
      String commandId, ISlashCommandInteractionEvent event) {
    final guildId = event.interaction.guild!.id;
    final userId = event.interaction.userAuthor!.id;
    return bucket[commandId]!.users.findOne((element) =>
        (element.guildId == guildId) && (element.userId == userId));
  }

  Future<void> triggerCooldown(String commandId,
      ISlashCommandInteractionEvent event, Duration duration) async {
    final guildId = event.interaction.guild!.id;
    final userId = event.interaction.userAuthor!.id;

    final bucketUser = findUser(commandId, event);
    if (bucketUser != null) {
      final bkUsers = bucket[commandId]!.users;
      bkUsers[bkUsers.indexOf(bucketUser)].lastCooldown =
          DateTime.now().toUtc();
      // remove user when cooldown over
      await timedTaskAsync(duration, () {
        bkUsers.remove(bucketUser);
      });
    } else {
      bucket[commandId]!
          .users
          .add(BucketGuildUser(guildId, userId, DateTime.now().toUtc()));
      // remove user when cooldown over
      unawaited(timedTaskAsync(duration, () {
        final bkUsers = bucket[commandId]!.users;
        final bucketUser = findUser(commandId, event);
        bkUsers.remove(bucketUser);
      }));
    }
  }
}

class BucketCommand {
  final String commandId;
  final List<BucketGuildUser> users;

  BucketCommand(this.commandId, this.users);
}

class BucketGuildUser {
  final Snowflake guildId;
  final Snowflake userId;
  DateTime lastCooldown;

  BucketGuildUser(this.guildId, this.userId, this.lastCooldown);

  CooldownInfo cooldownStatus(Duration cooldownDuration) {
    final toCompareTime = lastCooldown.add(cooldownDuration);
    final diff = toCompareTime.difference(DateTime.now().toUtc());
    final inCooldown = toCompareTime.isAfter(DateTime.now().toUtc());
    return CooldownInfo(inCooldown, diff);
  }
}

class CooldownInfo {
  final bool inCooldown;
  final Duration timeLeft;

  CooldownInfo(this.inCooldown, this.timeLeft);
}
