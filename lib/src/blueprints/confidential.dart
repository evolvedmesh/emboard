import 'package:json_annotation/json_annotation.dart';

import '../utils.dart';

part 'confidential.g.dart';

@JsonSerializable()
class Confidential {
  @JsonKey(name: 'bot_token')
  final String token;

  @JsonKey(name: 'db_uri')
  final String dbUri;

  @JsonKey(name: 'nasa_api_key')
  final String nasaApiKey;

  @JsonKey(name: 'dash_api_key_hash')
  final String dashApiKeyHash;

  @JsonKey(name: 'ssl_cert_pass')
  final String sslCertPass;
  final String topggToken;

  Confidential(this.token, this.dbUri, this.nasaApiKey, this.dashApiKeyHash,
      this.sslCertPass, this.topggToken);

  factory Confidential.fromJson(Json json) => _$ConfidentialFromJson(json);
}
