import 'package:json_annotation/json_annotation.dart';

import '../utils.dart';

part 'binance_crypto_price.g.dart';

@Deprecated('Don\'t use until removal of deprecation')
@JsonSerializable()
class BinancePrice {
  final String symbol;
  final String price;

  BinancePrice(this.symbol, this.price);

  factory BinancePrice.fromJson(Json json) => _$BinancePriceFromJson(json);
}
