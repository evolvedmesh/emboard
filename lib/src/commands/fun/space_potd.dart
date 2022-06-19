import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nyxx_interactions/nyxx_interactions.dart';

import '../../blueprints/custom_embed_builder.dart';
import '../../blueprints/nasa_apod.dart';
import '../../globals.dart';
import '../../utils.dart';
import '../../constants.dart';

/// Command that replies with astronomy picture of the day
Future<void> astroPicOfTheDay(ISlashCommandInteractionEvent event) async {
  final res = await http.get(Uri.parse(
      'https://api.nasa.gov/planetary/apod?api_key=${Globals.nasaApiKey}&hd=True'));
  if (res.statusCode != 200) {
    await event.respond(normalEmbed(
        '$errorEmoji | Could not get pic [code: `${res.statusCode}`]'));
    return;
  }
  final apodObj = NasaApod.fromJson(Json.from(json.decode(res.body) as Map));
  final emb = await CustomEmbedBuilder.builder(event.interaction.guild!.id);
  emb.title = apodObj.title;
  emb.imageUrl = apodObj.hdUrl;
  if (apodObj.copyright != null) {
    emb.description = '© | ${apodObj.copyright}';
  }
  await event.respond(createEmbed(emb));
}
