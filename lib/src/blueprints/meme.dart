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
  final List<String> previews;

  MemeReddit(this.postLink, this.subReddit, this.title, this.url, this.nsfw,
      this.spoiler, this.author, this.ups, this.previews);

  factory MemeReddit.fromJson(dynamic data) {
    return MemeReddit(
        data['postLink'] as String,
        data['subreddit'] as String,
        data['title'] as String,
        data['url'] as String,
        data['nsfw'] as bool,
        data['spoiler'] as bool,
        data['author'] as String,
        data['ups'] as int,
        (data['preview'] as List<dynamic>).cast<String>());
  }
}
