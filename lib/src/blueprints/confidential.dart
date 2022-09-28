import 'package:json_annotation/json_annotation.dart';

import '../utils.dart';

part 'confidential.g.dart';

@JsonSerializable()
class Confidential {
  final String dashApiIp;

  @JsonKey(name: 'botToken')
  final String token;

  @JsonKey(name: 'dbUri')
  final String dbUri;

  @JsonKey(name: 'nasaApiKey')
  final String nasaApiKey;

  @JsonKey(name: 'dashApiKeyHash')
  final String dashApiKeyHash;

  @JsonKey(name: 'sslCertPass')
  final String sslCertPass;
  final String topggToken;

  Confidential(this.dashApiIp, this.token, this.dbUri, this.nasaApiKey,
      this.dashApiKeyHash, this.sslCertPass, this.topggToken);

  factory Confidential.fromJson(Json json) => _$ConfidentialFromJson(json);
}
