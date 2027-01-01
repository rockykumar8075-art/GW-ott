# GW OTT India

## 1. Server (Node 18+)
    cd backend
    ADMIN_API_KEY=apna-lamba-secret node server.js
Windows PowerShell:

    $env:ADMIN_API_KEY="apna-lamba-secret"; node server.js

Admin panel: http://localhost:4000

## 2. App (Flutter 3.38.1+ aur Android Studio)
    cd app
    flutter create . --project-name gw_ott --org com.gwott --platforms android
    flutter pub get
    dart run tool/setup.dart
    flutter run

Asli phone par (same Wi-Fi), computer ka IP dein:

    flutter run --dart-define=API_BASE=http://192.168.1.5:4000

## Play Store se pehle
- Apna AdMob App ID (AndroidManifest.xml) aur Ad Unit ID (lib/ads.dart) lagayein.
- Server ko HTTPS par host karein, phir:
  `flutter build appbundle --dart-define=API_BASE=https://api.yourdomain.in`
- Release signing key banayein.
- Play Console: Families policy, content rating, privacy policy.
- Play Console > Subscriptions: ID `gw_ott_premium_2_yearly`, yearly base plan, daam ₹2.
- Subscription test Play ke internal testing track aur license tester se karein.
- Abhi purchase server par verify nahi hoti.
- Sirf licensed ya apna original content daalein.

## Abhi shamil nahi
Web series ke episodes, thumbnails, search, login, iOS setup.
