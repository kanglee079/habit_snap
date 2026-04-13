import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:flutter/foundation.dart';

class IAPService {
  static final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  static final StreamSubscription<List<PurchaseDetails>> _subscription =
      _inAppPurchase.purchaseStream.listen(_onPurchaseUpdate);

  static bool _isInitialized = false;
  static bool _isPurchased = false;
  static String? _activeProductId;

  // 在 App Store Connect 中配置产品 ID
  static const String monthlyProductId = 'habit_snap_premium_monthly';
  static const String yearlyProductId = 'habit_snap_premium_yearly';
  static const String lifetimeProductId = 'habit_snap_premium_lifetime';

  static final List<ProductDetails> _products = [];
  static List<ProductDetails> get products => _products;

  static bool get isPurchased => _isPurchased;
  static String? get activeProductId => _activeProductId;

  static Future<void> init() async {
    if (_isInitialized) return;

    final available = await _inAppPurchase.isAvailable();
    if (!available) {
      debugPrint('In-app purchase not available');
      return;
    }

    await _loadProducts();
    _isInitialized = true;
  }

  static Future<void> _loadProducts() async {
    final productIds = {
      monthlyProductId,
      yearlyProductId,
      lifetimeProductId,
    };

    final response = await _inAppPurchase.queryProductDetails(productIds);
    
    if (response.error == null) {
      _products.clear();
      _products.addAll(response.productDetails);
      _products.sort((a, b) {
        final aPrice = double.tryParse(a.rawPrice.toString()) ?? 0;
        final bPrice = double.tryParse(b.rawPrice.toString()) ?? 0;
        return aPrice.compareTo(bPrice);
      });
    } else {
      final code = response.error?.code;
      if (code != 'storekit_no_response' && code != 'storekit_duplicate_product_object') {
        debugPrint('Error loading products: ${response.error}');
      }
    }
  }

  static Future<bool> purchase(ProductDetails product) async {
    if (!_isInitialized) await init();

    final purchaseParam = PurchaseParam(productDetails: product);
    
    try {
      final result = await _inAppPurchase.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
      return result;
    } catch (e) {
      debugPrint('Purchase error: $e');
      return false;
    }
  }

  static Future<void> _onPurchaseUpdate(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    for (final details in purchaseDetailsList) {
      if (details.status == PurchaseStatus.purchased ||
          details.status == PurchaseStatus.restored) {
        _isPurchased = true;
        _activeProductId = details.productID;
        
        if (kDebugMode) {
          print('Purchase restored: ${details.productID}');
        }
      } else if (details.status == PurchaseStatus.error) {
        debugPrint('Purchase error: ${details.error}');
      }
      
      if (details.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(details);
      }
    }
  }

  static Future<bool> restorePurchases() async {
    try {
      await _inAppPurchase.restorePurchases();
      return _isPurchased;
    } catch (e) {
      debugPrint('Restore error: $e');
      return false;
    }
  }

  static ProductDetails? getProduct(String productId) {
    try {
      return _products.firstWhere((p) => p.id == productId);
    } catch (_) {
      return null;
    }
  }

  static void dispose() {
    _subscription.cancel();
  }
}
