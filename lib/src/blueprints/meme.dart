import 'package:json_annotation/json_annotation.dart';

import '../utils.dart';

part 'meme.g.dart';

@JsonSerializable()
class MemeReddit {
  final String postLink;
  final String subReddit;
  final String title;
  final String url;
  final bool nsfw;
  final bool spoiler;
  final String author;

  /// Upvotes of post
  final int ups;

  /// Alternative previews of image in post
  @JsonKey(name: 'preview')
  final List<String> previews;

  MemeReddit(this.postLink, this.subReddit, this.title, this.url, this.nsfw,
      this.spoiler, this.author, this.ups, this.previews);

  factory MemeReddit.fromJson(Json json) => _$MemeRedditFromJson(json);
}
