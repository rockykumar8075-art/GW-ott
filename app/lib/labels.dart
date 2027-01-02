/// Google Play Console mein same Subscription ID banayein aur India price ₹2 / year set karein
const String kYearlyPlanId = 'gw_ott_premium_2_yearly';
const Set<String> kPlanIds = {kYearlyPlanId};

/// All-language labels (missing key automatically English par fallback karegi)
const Map<String, Map<String, String>> kUpdatedLabels = {
  'en': {
    'new_movie': 'New Movies',
    'old_movie': 'Old Movies',
    'new_song': 'New Songs',
    'old_song': 'Old Songs',
    'cartoon': 'Cartoons',
    'series': 'Web Series',
    'anime': 'Anime',
    'yearly': 'Premium — ₹2 / year',
    'plan_desc': 'Ad-free New & Old Movies, New & Old Songs, Series, and Cartoons in all languages.',
  },
  'hi': {
    'new_movie': 'नई मूवीज़',
    'old_movie': 'पुरानी मूवीज़',
    'new_song': 'नए गाने',
    'old_song': 'पुराने गाने',
    'cartoon': 'कार्टून',
    'series': 'वेब सीरीज़',
    'anime': 'एनिमे',
    'yearly': 'प्रीमियम — ₹2 / साल',
    'plan_desc': 'सभी भाषाओं में बिना विज्ञापन नई-पुरानी मूवीज़, नए-पुराने गाने, सीरीज़ और कार्टून।',
  },
  'pa': {
    'new_movie': 'ਨਵੀਆਂ ਮੂਵੀਜ਼',
    'old_movie': 'ਪੁਰਾਣੀਆਂ ਮੂਵੀਜ਼',
    'new_song': 'ਨਵੇਂ ਗਾਣੇ',
    'old_song': 'ਪੁਰਾਣੇ ਗਾਣੇ',
    'cartoon': 'ਕਾਰਟੂਨ',
    'series': 'ਵੈੱਬ ਸੀਰੀਜ਼',
    'anime': 'Anime',
    'yearly': 'ਪ੍ਰੀਮੀਅਮ — ₹2 / ਸਾਲ',
    'plan_desc': 'ਸਾਰੀਆਂ ਭਾਸ਼ਾਵਾਂ ਵਿੱਚ ਬਿਨਾਂ ਇਸ਼ਤਿਹਾਰ ਨਵੀਆਂ-ਪੁਰਾਣੀਆਂ ਮੂਵੀਜ਼, ਗਾਣੇ, ਸੀਰੀਜ਼ ਅਤੇ ਕਾਰਟੂਨ।',
  },
  'ta': {
    'new_movie': 'புதிய படங்கள்',
    'old_movie': 'பழைய படங்கள்',
    'new_song': 'புதிய பாடல்கள்',
    'old_song': 'பழைய பாடல்கள்',
    'cartoon': 'கார்ட்டூன்',
    'series': 'தொடர்கள்',
    'anime': 'Anime',
    'yearly': 'பிரீமியம் — ₹2 / ஆண்டு',
  },
  'te': {
    'new_movie': 'కొత్త సినిమాలు',
    'old_movie': 'పాత సినిమాలు',
    'new_song': 'కొత్త పాటలు',
    'old_song': 'పాత పాటలు',
    'cartoon': 'కార్టూన్',
    'series': 'సిరీస్',
    'anime': 'Anime',
    'yearly': 'ప్రీమియం — ₹2 / సంవత్సరం',
  },
  'bn': {
    'new_movie': 'নতুন সিনেমা',
    'old_movie': 'পুরানো সিনেমা',
    'new_song': 'নতুন গান',
    'old_song': 'পুরানো গান',
    'cartoon': 'কার্টুন',
    'series': 'সিরিজ',
    'anime': 'Anime',
    'yearly': 'প্রিমিয়াম — ₹2 / বছর',
  },
  'mr': {
    'new_movie': 'नवीन चित्रपट',
    'old_movie': 'जुने चित्रपट',
    'new_song': 'नवीन गाणी',
    'old_song': 'जुनी गाणी',
    'cartoon': 'कार्टून',
    'series': 'सिरीज',
    'anime': 'Anime',
    'yearly': 'प्रीमियम — ₹2 / वर्ष',
  },
  'ur': {
    'new_movie': 'نئی فلمیں',
    'old_movie': 'پرانی فلمیں',
    'new_song': 'نئے گانے',
    'old_song': 'پرانے گانے',
    'cartoon': 'کارٹون',
    'series': 'سیریز',
    'anime': 'Anime',
    'yearly': 'پریمیم — ₹2 / سال',
  },
};

const List<String> kAllCategories = [
  'all',
  'new_movie',
  'old_movie',
  'new_song',
  'old_song',
  'series',
  'anime',
  'cartoon',
];

String label(String lang, String key) =>
    kUpdatedLabels[lang]?[key] ?? kUpdatedLabels['en']![key] ?? key;
