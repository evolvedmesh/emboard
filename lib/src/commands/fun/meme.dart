import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/custom_embed_builder.dart';
import '../../blueprints/meme.dart';
import '../../constants.dart';
import '../../utils.dart';

/// Command that replies with a meme from r/memes
Future<void> meme(ISlashCommandInteractionEvent event) async {
  final res = await http.get(Uri.parse('https://meme-api.herokuapp.com/gimme'));
  if (res.statusCode != 200) {
    await event.respond(normalEmbed(
        '$errorEmoji | Could not get meme [code: `${res.statusCode}`]'));
    return;
  }
  final memeObj = MemeReddit.fromJson(Json.from(json.decode(res.body) as Map));
  final emb = await CustomEmbedBuilder.builder(event.interaction.guild!.id);
  emb.title = memeObj.title;
  emb.url = memeObj.postLink;
  emb.imageUrl = memeObj.url;

  await event.respond(createEmbed(emb));
}
