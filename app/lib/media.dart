import 'dart:convert';
import 'package:http/http.dart' as http;

// Emulator se computer ka localhost = 10.0.2.2
const apiBase =
    String.fromEnvironment('API_BASE', defaultValue: 'http://10.0.2.2:4000');

class Media {
  Media.fromJson(Map<String, dynamic> j)
      : category = j['category'] as String,
        ageRating = j['ageRating'] as String,
        streamUrl = j['streamUrl'] as String,
        midRolls = List<int>.from(j['midRollSeconds'] as List),
        translations =
            List<Map<String, dynamic>>.from(j['translations'] as List);

  final String category, ageRating, streamUrl;
  final List<int> midRolls;
  final List<Map<String, dynamic>> translations;

  Map<String, dynamic> _text(String lang) => translations.firstWhere(
        (t) => t['langCode'] == lang,
        orElse: () => translations.first,
      );
  String title(String lang) => _text(lang)['title'] as String;
  String synopsis(String lang) => (_text(lang)['synopsis'] ?? '') as String;
}

Future<List<Media>> fetchMedia({required bool kids}) async {
  final res = await http
      .get(Uri.parse('$apiBase/v1/media${kids ? '?kids=1' : ''}'))
      .timeout(const Duration(seconds: 10));
  if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
  final list = jsonDecode(utf8.decode(res.bodyBytes)) as List;
  return list.map((e) => Media.fromJson(e as Map<String, dynamic>)).toList();
}
