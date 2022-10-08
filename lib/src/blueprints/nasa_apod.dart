import 'package:json_annotation/json_annotation.dart';

import '../utils.dart';

part 'nasa_apod.g.dart';

@JsonSerializable()
class NasaApod {
  final String? copyright;

  /// Creation date
  final String date;

  /// Description of post
  final String? explanation;

  /// URL of image source
  @JsonKey(name: 'hdurl')
  final String? hdUrl;

  @JsonKey(name: 'media_type')
  final String mediaType;

  @JsonKey(name: 'service_version')
  final String serviceVersion;
  final String title;
  final String url;

  NasaApod(this.copyright, this.date, this.explanation, this.hdUrl,
      this.mediaType, this.serviceVersion, this.title, this.url);

  factory NasaApod.fromJson(Json json) => _$NasaApodFromJson(json);
}
