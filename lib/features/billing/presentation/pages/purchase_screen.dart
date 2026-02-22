import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../bloc/wallet_bloc.dart';

class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<WalletBloc, WalletState>(
      listener: (context, state) {
        if (state is PurchaseSuccess) {
          AppSnackbar.showSuccess(context, 'Credits purchased successfully!');
          Navigator.of(context).pop();
        } else if (state is WalletError) {
          AppSnackbar.showError(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Purchase Credits'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Select a Package',
              style: AppTextStyles.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Credits are used for calls and messages.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _PackageCard(
              credits: 100,
              price: 10,
              onTap: () => _purchase(context, 100),
            ),
            const SizedBox(height: 16),
            _PackageCard(
              credits: 300,
              price: 25,
              isPopular: true,
              onTap: () => _purchase(context, 300),
            ),
            const SizedBox(height: 16),
            _PackageCard(
              credits: 700,
              price: 50,
              onTap: () => _purchase(context, 700),
            ),
            const SizedBox(height: 32),
            const Text(
              'SECURE PAYMENT',
              style: TextStyle(
                color: AppColors.textDisabled,
                letterSpacing: 2,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _purchase(BuildContext context, double amount) {
    context.read<WalletBloc>().add(PurchaseCreditsRequested(amount: amount));
  }
}

class _PackageCard extends StatelessWidget {
  final double credits;
  final double price;
  final bool isPopular;
  final VoidCallback onTap;

  const _PackageCard({
    required this.credits,
    required this.price,
    this.isPopular = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, state) {
        final isLoading = state is WalletLoading;

        return InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isPopular ? AppColors.primary : AppColors.border,
                width: isPopular ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isPopular)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'MOST POPULAR',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      Text(
                        '${credits.toStringAsFixed(0)} Credits',
                        style: AppTextStyles.titleLarge,
                      ),
                      Text(
                        'Value package',
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Text(
                  '\$$price',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
