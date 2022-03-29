class Confidential {
  final String token;
  final String dbUri;
  final String nasaApiKey;
  final String dashApiKeyHash;
  final String sslCertPass;
  final String topggToken;

  Confidential(this.token, this.dbUri, this.nasaApiKey, this.dashApiKeyHash,
      this.sslCertPass, this.topggToken);

  factory Confidential.fromJson(dynamic data) {
    return Confidential(
        data['bot_token'] as String,
        data['db_uri'] as String,
        data['nasa_api_key'] as String,
        data['dash_api_key_hash'] as String,
        data['ssl_cert_pass'] as String,
        data['topggToken'] as String);
  }
}
