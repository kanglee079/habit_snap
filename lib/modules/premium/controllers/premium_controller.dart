import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../controllers/app_controller.dart';
import '../../../data/services/iap_service.dart';
import '../../../core/constants/app_constants.dart';

class PremiumController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isPurchasing = false.obs;
  final RxList<ProductDetails> products = <ProductDetails>[].obs;
  final RxString selectedProductId = ''.obs;

  AppController get appController => AppController.to;

  bool get isPremium => appController.isPremium.value;

  static final List<Map<String, dynamic>> features = [
    {'icon': Icons.all_inclusive, 'title': 'Unlimited Habits', 'desc': 'Add as many habits as you want'},
    {'icon': Icons.analytics, 'title': 'Advanced Stats', 'desc': 'View detailed analytics'},
    {'icon': Icons.workspace_premium, 'title': 'Premium Templates', 'desc': 'Unlock all habit templates'},
    {'icon': Icons.notifications_active, 'title': 'Smart Reminders', 'desc': 'More flexible notifications'},
    {'icon': Icons.palette, 'title': 'Premium Themes', 'desc': 'More beautiful color themes'},
    {'icon': Icons.history, 'title': 'Unlimited History', 'desc': 'View full habit history'},
    {'icon': Icons.auto_awesome, 'title': 'AI Insights', 'desc': 'Smart daily encouragement (on-device)'},
    {'icon': Icons.lightbulb, 'title': 'AI Habit Coach', 'desc': 'Personalized habit suggestions'},
  ];

  @override
  void onInit() {
    super.onInit();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    isLoading.value = true;
    await IAPService.init();
    products.value = IAPService.products;
    
    if (products.isNotEmpty) {
      selectedProductId.value = products.first.id;
    }
    
    isLoading.value = false;
  }

  void selectProduct(String productId) {
    selectedProductId.value = productId;
  }

  Future<void> purchase() async {
    if (isPurchasing.value) return;
    
    final product = IAPService.getProduct(selectedProductId.value);
    if (product == null) {
      Get.snackbar('Error', 'Could not get product info');
      return;
    }

    isPurchasing.value = true;
    
    try {
      final success = await IAPService.purchase(product);
      
      if (success) {
        await appController.activatePremium(selectedProductId.value);
        Get.back();
        Get.snackbar(
          'Congratulations!',
          'You have unlocked Premium',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Purchase failed', 'Please try again later');
    } finally {
      isPurchasing.value = false;
    }
  }

  Future<void> restorePurchases() async {
    isLoading.value = true;
    
    try {
      final restored = await IAPService.restorePurchases();
      
      if (restored) {
        await appController.activatePremium(IAPService.activeProductId ?? 'lifetime');
        Get.snackbar(
          'Restored',
          'Your premium is now active',
          backgroundColor: AppColors.success,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar('No purchases found', 'Contact support if you need help');
      }
    } catch (e) {
      Get.snackbar('Restore failed', 'Please try again later');
    } finally {
      isLoading.value = false;
    }
  }

  String getProductPrice(String productId) {
    final product = IAPService.getProduct(productId);
    if (product == null) return '';
    return product.rawPrice > 0 
        ? product.price 
        : 'Free';
  }

  String getProductPeriod(String productId) {
    if (productId.contains('monthly')) return 'Month';
    if (productId.contains('yearly')) return 'Year';
    if (productId.contains('lifetime')) return 'Lifetime';
    return '';
  }
}
