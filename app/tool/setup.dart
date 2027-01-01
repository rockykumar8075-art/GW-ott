// `flutter create` ke baad ek baar chalayein: dart run tool/setup.dart
import 'dart:io';

void main() {
  final main = File('android/app/src/main/AndroidManifest.xml');
  var xml = main.readAsStringSync();
  if (!xml.contains('android.permission.INTERNET')) {
    xml = xml.replaceFirst('<application',
        '<uses-permission android:name="android.permission.INTERNET"/>\n    <application');
  }
  if (!xml.contains('com.google.android.gms.ads.APPLICATION_ID')) {
    // Test App ID - release se pehle apna AdMob App ID lagayein
    xml = xml.replaceFirst('</application>',
        '    <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-3940256099942544~3347511713"/>\n    </application>');
  }
  // Bachchon ki app: advertising ID permission hata dein
  if (!xml.contains('com.google.android.gms.permission.AD_ID')) {
    xml = xml.replaceFirst('<manifest ',
        '<manifest xmlns:tools="http://schemas.android.com/tools" ');
    xml = xml.replaceFirst('<application',
        '<uses-permission android:name="com.google.android.gms.permission.AD_ID" tools:node="remove"/>\n    <application');
  }
  main.writeAsStringSync(xml);

  // http:// sirf debug build mein
  File('android/app/src/debug/AndroidManifest.xml').writeAsStringSync('''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>
    <application android:usesCleartextTraffic="true"/>
</manifest>
''');

  final test = File('test/widget_test.dart');
  if (test.existsSync()) test.deleteSync();
  print('Android setup ho gaya');
}
