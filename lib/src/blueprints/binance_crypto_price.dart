@Deprecated('Don\'t use until removal of deprecation')
class BinancePrice {
  final String symbol;
  final String price;

  BinancePrice(this.symbol, this.price);

  factory BinancePrice.fromJson(dynamic data) {
    return BinancePrice(data['symbol'] as String, data['price'] as String);
  }
}
