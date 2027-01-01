import 'dart:math';
import 'package:flutter/material.dart';
import 'ads.dart';
import 'labels.dart';
import 'media.dart';
import 'player.dart';
import 'premium.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Premium.init();
  await Ads.init();
  runApp(MaterialApp(
    title: 'GW OTT India',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const HomeScreen(),
  ));
}

const languages = {
  'hi': 'हिन्दी', 'en': 'English', 'as': 'অসমীয়া', 'bn': 'বাংলা',
  'brx': 'बड़ो', 'doi': 'डोगरी', 'gu': 'ગુજરાતી', 'kn': 'ಕನ್ನಡ',
  'ks': 'كٲشُر', 'kok': 'कोंकणी', 'mai': 'मैथिली', 'ml': 'മലയാളം',
  'mni': 'ꯃꯩꯇꯩꯂꯣꯟ', 'mr': 'मराठी', 'ne': 'नेपाली', 'or': 'ଓଡ଼ିଆ',
  'pa': 'ਪੰਜਾਬੀ', 'sa': 'संस्कृतम्', 'sat': 'ᱥᱟᱱᱛᱟᱲᱤ', 'sd': 'سنڌي',
  'ta': 'தமிழ்', 'te': 'తెలుగు', 'ur': 'اردو',
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _lang = 'hi';
  bool _kids = false;
  String _category = 'all';
  late Future<List<Media>> _items = fetchMedia(kids: _kids);

  void _reload() => setState(() {
        _items = fetchMedia(kids: _kids);
      });

  Future<void> _toggleKids() async {
    if (_kids && !await _parentGate()) return;
    if (!mounted) return;
    _kids = !_kids;
    _category = 'all';
    _reload();
  }

  // Bachche aasani se Kids Mode se bahar na jayein
  Future<bool> _parentGate() async {
    final a = 6 + Random().nextInt(4), b = 6 + Random().nextInt(4);
    var answer = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Parents ke liye: $a × $b = ?'),
        content: TextField(
          keyboardType: TextInputType.number,
          onChanged: (v) => answer = v,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, answer.trim() == '${a * b}'),
              child: const Text('OK')),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _open(Media m) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => PlayerScreen(media: m, title: m.title(_lang))),
    );
    Ads.showBreak(onDone: () {}); // player band hone par break ad
  }

  // Kharidne se pehle parent lock
  Future<void> _buyPremium() async {
    if (!await _parentGate()) return;
    try {
      final product = await Premium.product();
      if (!mounted) return;
      if (product == null) return _message('Premium abhi uplabdh nahi hai');
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          // daam hamesha Play Store wala dikhayein
          title: Text(
              '${label(_lang, 'yearly').split('—').first.trim()} — ${product.price}'),
          content: Text('${label(_lang, 'plan_desc')}\n\n'
              'Apne aap renew hota hai; Play Store se kabhi bhi band karein.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Nahi')),
            FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Khareedein')),
          ],
        ),
      );
      if (ok == true) await Premium.buy(product);
    } catch (e) {
      if (mounted) _message('Kharid nahi ho payi');
    }
  }

  void _message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_kids ? 'GW Kids' : 'GW OTT India'),
        actions: [
          DropdownButton<String>(
            value: _lang,
            underline: const SizedBox(),
            items: [
              for (final e in languages.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _lang = v!),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: Premium.active,
            builder: (_, premium, __) => IconButton(
              tooltip: 'Premium',
              icon: Icon(premium ? Icons.star : Icons.star_border),
              onPressed: premium
                  ? () => _message('Premium chalu hai')
                  : _buyPremium,
            ),
          ),
          IconButton(
            tooltip: 'Kids Mode',
            icon: Icon(_kids ? Icons.lock : Icons.child_care),
            onPressed: _toggleKids,
          ),
        ],
      ),
      body: FutureBuilder<List<Media>>(
        future: _items,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: FilledButton(
                  onPressed: _reload,
                  child: const Text('Server se connect nahi hua. Retry')),
            );
          }
          final items = snap.data!.where((m) => m.ageRating != 'A').toList();
          if (items.isEmpty) {
            return const Center(child: Text('Abhi koi content nahi hai'));
          }
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    for (final c in kAllCategories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c == 'all'
                              ? (_lang == 'en' ? 'All' : 'सभी')
                              : label(_lang, c)),
                          selected: _category == c,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final c in kAllCategories.skip(1))
                      if ((_category == 'all' || _category == c) &&
                          items.any((m) => m.category == c)) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                          child: Text(label(_lang, c),
                              style: Theme.of(context).textTheme.titleLarge),
                        ),
                        for (final m in items.where((m) => m.category == c))
                          ListTile(
                            leading:
                                const Icon(Icons.play_circle_fill, size: 40),
                            title: Text(m.title(_lang)),
                            subtitle:
                                Text('${m.ageRating} • ${m.synopsis(_lang)}'),
                            onTap: () => _open(m),
                          ),
                      ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
