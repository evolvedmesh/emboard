class NasaApod {
  final String? copyright;

  /// Creation date
  final String date;

  /// Description of post
  final String? explanation;

  /// URL of image source
  final String hdUrl;
  final String mediaType;
  final String serviceVersion;
  final String title;
  final String url;

  NasaApod(this.copyright, this.date, this.explanation, this.hdUrl,
      this.mediaType, this.serviceVersion, this.title, this.url);

  static NasaApod fromJson(dynamic data) {
    String? expl;
    String? cpyrt;
    if ((data as Map).containsKey('explanation')) {
      expl = data['explanation'] as String;
    } else {
      expl = null;
    }
    if (data.containsKey('copyright')) {
      cpyrt = data['copyright'] as String;
    } else {
      cpyrt = null;
    }
    return NasaApod(
        cpyrt,
        data['date'] as String,
        expl,
        data['hdurl'] as String,
        data['media_type'] as String,
        data['service_version'] as String,
        data['title'] as String,
        data['url'] as String);
  }
}
