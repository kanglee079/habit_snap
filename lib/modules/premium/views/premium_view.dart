import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/legal_urls.dart';
import '../../../core/theme/theme_ext.dart';
import '../../../core/widgets/buttons.dart';
import '../controllers/premium_controller.dart';

class PremiumView extends GetView<PremiumController> {
  const PremiumView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context),
              _buildFeatures(context),
              _buildPricing(context),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.spacing2xl),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 40),
              const Text(
                'Unlock Premium',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacing2xl),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.workspace_premium,
              size: 56,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppDimens.spacingLg),
          const Text(
            'Unlock Full Potential',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppDimens.spacingSm),
          const Text(
            'Unlock all premium features for better habit building',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatures(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderCol = cs.outline.withValues(alpha: 0.45);
    return Padding(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Premium Features',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: AppDimens.spacingLg),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppDimens.spacingMd,
              mainAxisSpacing: AppDimens.spacingMd,
              childAspectRatio: 1.3,
            ),
            itemCount: PremiumController.features.length,
            itemBuilder: (context, index) {
              final feature = PremiumController.features[index];
              return Container(
                padding: const EdgeInsets.all(AppDimens.spacingMd),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      ),
                      child: Icon(
                        feature['icon'] as IconData,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      feature['title'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      feature['desc'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        color: context.textMediumEmphasis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPricing(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final outlineB = cs.outline.withValues(alpha: 0.45);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Plan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: AppDimens.spacingLg),
          Obx(() {
            final products = controller.products;
            
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            
            if (products.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(AppDimens.spacingLg),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                  border: Border.all(color: outlineB),
                ),
                child: Column(
                  children: [
                    Icon(Icons.info_outline, color: context.textMediumEmphasis),
                    const SizedBox(height: AppDimens.spacingSm),
                    Text(
                      'In-app purchase will be available after App Store review',
                      style: TextStyle(color: context.textMediumEmphasis),
                    ),
                  ],
                ),
              );
            }
            
            return Column(
              children: products.map((product) {
                final isSelected = controller.selectedProductId.value == product.id;
                final period = product.id.contains('monthly') 
                    ? 'Month' 
                    : product.id.contains('yearly') 
                        ? 'Year' 
                        : 'Lifetime';
                
                return GestureDetector(
                  onTap: () => controller.selectProduct(product.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: AppDimens.spacingMd),
                    padding: const EdgeInsets.all(AppDimens.spacingLg),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(AppDimens.radiusLg),
                      border: Border.all(
                        color: isSelected ? cs.primary : outlineB,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? cs.primary : Colors.transparent,
                            border: Border.all(
                              color: isSelected ? cs.primary : cs.outline,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, size: 16, color: Colors.white)
                              : null,
                        ),
                        const SizedBox(width: AppDimens.spacingMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    period,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  if (product.id.contains('yearly')) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'Best Value',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                'Unlock all premium features',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.textMediumEmphasis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          product.price,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? cs.primary : cs.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: AppDimens.spacingLg),
          Obx(() => PrimaryButton(
            text: 'Unlock Now',
            isLoading: controller.isPurchasing.value,
            onPressed: controller.products.isNotEmpty 
                ? controller.purchase 
                : null,
          )),
          const SizedBox(height: AppDimens.spacingMd),
          Center(
            child: TextButton(
              onPressed: controller.restorePurchases,
              child: const Text('Restore Purchases'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final low = context.textLowEmphasis;
    final subtle = context.outlineSubtle;
    return Padding(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      child: Column(
        children: [
          Text(
            'Subscription will auto-renew. Cancel in settings.',
            style: TextStyle(
              fontSize: 11,
              color: low,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.spacingSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () async {
                  await launchUrl(
                    Uri.parse(LegalUrls.privacyPolicy),
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: Text(
                  'Privacy Policy',
                  style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary),
                ),
              ),
              Text('|', style: TextStyle(color: subtle)),
              TextButton(
                onPressed: () async {
                  await launchUrl(
                    Uri.parse(LegalUrls.termsOfService),
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: Text(
                  'Terms of Service',
                  style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacingXl),
        ],
      ),
    );
  }
}
