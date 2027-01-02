import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
          seedColor: kAccent, brightness: Brightness.dark, primary: kAccent),
      scaffoldBackgroundColor: kBackground,
      appBarTheme: const AppBarTheme(backgroundColor: kBackground),
    ),
    home: const HomeScreen(),
  ));
}

const kAccent = Color(0xFFFF5722);
const kBackground = Color(0xFF0B0B0F);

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
  String _query = '';
  final _search = TextEditingController();
  late Future<List<Media>> _items = fetchMedia(kids: _kids);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOfferPremium());
  }

  // Pehle 30 din koi offer nahi, uske baad hafte mein ek baar
  Future<void> _maybeOfferPremium() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    const day = Duration.millisecondsPerDay;
    final first = prefs.getInt('first_open') ?? now;
    await prefs.setInt('first_open', first);
    final last = prefs.getInt('last_offer') ?? 0;
    if (now - first < 30 * day || now - last < 7 * day) return;
    if (!mounted || _kids || Premium.active.value) return;
    await prefs.setInt('last_offer', now);
    if (!mounted) return;
    final see = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(label(_lang, 'yearly')),
        content: Text(label(_lang, 'plan_desc')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(_lang == 'en' ? 'Not now' : 'अभी नहीं')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(_lang == 'en' ? 'View' : 'देखें')),
        ],
      ),
    );
    if (see == true && mounted) await _buyPremium();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  void _reload() => setState(() {
        _items = fetchMedia(kids: _kids);
      });

  Future<void> _toggleKids() async {
    if (_kids && !await _parentGate()) return;
    if (!mounted) return;
    _kids = !_kids;
    _category = 'all';
    _search.clear();
    _query = '';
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
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: _lang == 'en'
                        ? 'Search movies, songs...'
                        : 'मूवी, गाना खोजें...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _clearSearch),
                    filled: true,
                    isDense: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none),
                  ),
                ),
              ),
              if (_query.trim().isEmpty) _chips(),
              Expanded(
                child: _query.trim().isEmpty ? _browse(items) : _results(items),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chips() => SingleChildScrollView(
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
      );

  // Bada banner + category wali rows
  Widget _browse(List<Media> items) {
    final shown = _category == 'all'
        ? items
        : items.where((m) => m.category == _category).toList();
    if (shown.isEmpty) {
      return const Center(child: Text('Abhi koi content nahi hai'));
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _banner(shown.last), // sabse naya add kiya hua
        for (final c in kAllCategories.skip(1))
          if (shown.any((m) => m.category == c)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
              child: Text(label(_lang, c),
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            SizedBox(
              height: 180,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  for (final m in shown.where((m) => m.category == c))
                    SizedBox(
                      width: 128,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _poster(m),
                      ),
                    ),
                ],
              ),
            ),
          ],
      ],
    );
  }

  // Har bhasha ke naam mein dhoondhta hai
  Widget _results(List<Media> items) {
    final q = _query.trim().toLowerCase();
    final found = items
        .where((m) => m.translations
            .any((t) => '${t['title']}'.toLowerCase().contains(q)))
        .toList();
    if (found.isEmpty) {
      return Center(
          child: Text(_lang == 'en' ? 'Nothing found' : 'कुछ नहीं मिला'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        childAspectRatio: 0.68,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: found.length,
      itemBuilder: (_, i) => _poster(found[i]),
    );
  }

  // Thumbnail abhi nahi hain, isliye rang wala poster
  List<Color> _colors(Media m) {
    final hue = (m.streamUrl.hashCode % 360).toDouble();
    return [
      HSLColor.fromAHSL(1, hue, 0.55, 0.38).toColor(),
      HSLColor.fromAHSL(1, hue, 0.55, 0.12).toColor(),
    ];
  }

  Widget _poster(Media m) => Material(
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _colors(m)),
          ),
          child: InkWell(
            onTap: () => _open(m),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.ageRating,
                      style: Theme.of(context).textTheme.labelSmall),
                  const Expanded(
                      child: Center(
                          child: Icon(Icons.play_circle_fill, size: 40))),
                  Text(m.title(_lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _banner(Media m) => Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(minHeight: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _colors(m)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.title(_lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('${m.ageRating} • ${m.synopsis(_lang)}',
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _open(m),
              icon: const Icon(Icons.play_arrow),
              label: Text(_lang == 'en' ? 'Play' : 'चलाएँ'),
            ),
          ],
        ),
      );
}
