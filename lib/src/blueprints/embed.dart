import 'package:json_annotation/json_annotation.dart';
import 'package:nyxx/nyxx.dart';

import '../utils.dart';

part 'embed.g.dart';

@JsonSerializable()
class ApiEmbed {
  @JsonKey(fromJson: snowflakeFromJson, toJson: snowflakeToJson)
  final Snowflake guildId;

  @JsonKey(fromJson: snowflakeFromJson, toJson: snowflakeToJson)
  final Snowflake channelId;
  final DiscordEmbed payload;

  ApiEmbed(this.guildId, this.channelId, this.payload);

  factory ApiEmbed.fromJson(Json json) => _$ApiEmbedFromJson(json);
}

@JsonSerializable()
class DiscordEmbed {
  final String? title;
  final String? description;

  /// Title URL
  final String? url;

  /// Hex RGB without `#`
  final String? color;
  final DiscordEmbedThumbnail? thumbnail;
  final DiscordEmbedImage? image;
  final List<DiscordEmbedField>? fields;

  DiscordEmbed(this.title, this.description, this.url, this.color,
      this.thumbnail, this.image, this.fields);

  factory DiscordEmbed.fromJson(Json json) => _$DiscordEmbedFromJson(json);
}

@JsonSerializable()
class DiscordEmbedThumbnail {
  final String? url;

  DiscordEmbedThumbnail(this.url);

  factory DiscordEmbedThumbnail.fromJson(Json json) =>
      _$DiscordEmbedThumbnailFromJson(json);
}

@JsonSerializable()
class DiscordEmbedImage {
  final String? url;

  DiscordEmbedImage(this.url);

  factory DiscordEmbedImage.fromJson(Json json) =>
      _$DiscordEmbedImageFromJson(json);
}

@JsonSerializable()
class DiscordEmbedField {
  final String name;
  final String value;
  final bool inline;

  DiscordEmbedField(this.name, this.value, {this.inline = false});

  factory DiscordEmbedField.fromJson(Json json) =>
      _$DiscordEmbedFieldFromJson(json);
}
