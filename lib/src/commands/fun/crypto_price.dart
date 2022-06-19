import 'dart:convert';

import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/binance_crypto_price.dart';
import '../../blueprints/custom_embed_builder.dart';
import '../../constants.dart';
import '../../utils.dart';
import 'package:http/http.dart' as http;

/// Command that bans a user from server
///
/// - *This command is guild only*
Future<void> cryptoPrice(ISlashCommandInteractionEvent event) async {
  // args
  final symbol = (event.getArg('symbol').value as String).toUpperCase();
  // implementation
  final res = await http.get(Uri.parse(
      'https://api.binance.com/api/v3/ticker/price?symbol=${symbol}USDT'));
  if (res.statusCode != 200) {
    await event.respond(normalEmbed(
        '$errorEmoji | Could not get price [code: `${res.statusCode}`]'));
    return;
  }

  final binanceObj =
      BinancePrice.fromJson(Json.from(json.decode(res.body) as Map));

  final emb = await CustomEmbedBuilder.builder(event.interaction.guild!.id);
  emb.title = 'Pair | $symbol / USDT';
  emb.url = 'https://www.binance.com/en/trade/${symbol}_USDT';
  emb.addField(name: 'Tether (USDT)', content: binanceObj.price);

  await event.respond(createEmbed(emb));
}

/*
 * Args for command 
 */

/// Symbol arg for `cryptoPrice` command
///
/// - *This arg is required*
final symbolArgCryptoPrice = CommandOptionBuilder(
    CommandOptionType.string, 'symbol', 'Type in a valid crypto symbol',
    required: true);
