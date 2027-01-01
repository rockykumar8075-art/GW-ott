import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'labels.dart';

/// Premium = bina vigyapan. Daam Play Console se aata hai, code mein nahi.
class Premium {
  static const productId = kYearlyPlanId;
  static final active = ValueNotifier<bool>(false);
  static final _store = InAppPurchase.instance;
  static StreamSubscription<List<PurchaseDetails>>? _updates;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    active.value = prefs.getBool(productId) ?? false; // offline ke liye
    _updates ??= _store.purchaseStream.listen(
      (list) async {
        for (final p in list) {
          await _handle(p);
        }
      },
      onError: (Object e) => debugPrint('Purchase error: $e'),
    );
    unawaited(refresh());
  }

  /// Play se poochta hai ki subscription abhi chalu hai ya nahi
  static Future<void> refresh() async {
    try {
      if (!await _store.isAvailable()) return;
      final response = await _store
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
          .queryPastPurchases();
      if (response.error != null) return; // error par purana status rakhein
      var found = false;
      for (final p in response.pastPurchases) {
        if (p.productID != productId || p.status == PurchaseStatus.pending) {
          continue;
        }
        found = true;
        if (p.pendingCompletePurchase) await _store.completePurchase(p);
      }
      await _set(found);
    } catch (e) {
      debugPrint('Premium check fail: $e');
    }
  }

  static Future<ProductDetails?> product() async {
    if (!await _store.isAvailable()) return null;
    final response = await _store.queryProductDetails(kPlanIds);
    return response.productDetails.isEmpty
        ? null
        : response.productDetails.first;
  }

  static Future<void> buy(ProductDetails product) => _store.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: product));

  static Future<void> _handle(PurchaseDetails p) async {
    if (p.productID == productId &&
        (p.status == PurchaseStatus.purchased ||
            p.status == PurchaseStatus.restored)) {
      await _set(true);
    }
    // Acknowledge na karein to Play 3 din mein refund kar deta hai
    if (p.pendingCompletePurchase) await _store.completePurchase(p);
  }

  static Future<void> _set(bool value) async {
    active.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(productId, value);
  }
}
