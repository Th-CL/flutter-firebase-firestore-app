import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// Widget para itens de ajuda
class HelpItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  
  const HelpItem({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: AppDimensions.iconSize,
              color: AppColors.successDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.helpTitle),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTextStyles.helpDescription.copyWith(
                    color: AppColors.greyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget para a seção de dicas úteis
class TipsSection extends StatelessWidget {
  const TipsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        border: Border.all(color: AppColors.infoBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.info, color: AppColors.infoBlue),
              const SizedBox(width: AppDimensions.paddingSmall),
              const Expanded(
                child: Text(
                  AppStrings.usefulTips,
                  style: AppTextStyles.tipsTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          const Text(
            AppStrings.tipsText,
            style: AppTextStyles.tips,
          ),
        ],
      ),
    );
  }
}

/// Dialog completo de ajuda
class HelpDialog extends StatelessWidget {
  const HelpDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.help_outline, color: Colors.green),
          SizedBox(width: AppDimensions.paddingSmall),
          Text(AppStrings.helpSupport),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * AppDimensions.maxDialogHeight,
          maxWidth: MediaQuery.of(context).size.width * AppDimensions.maxDialogWidth,
        ),
        child: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppStrings.howToUse, style: AppTextStyles.headline),
              SizedBox(height: 12),
              HelpItem(
                icon: Icons.add_circle,
                title: AppStrings.createList,
                description: AppStrings.createListHelp,
              ),
              HelpItem(
                icon: Icons.edit,
                title: AppStrings.editList,
                description: AppStrings.editListHelp,
              ),
              HelpItem(
                icon: Icons.delete,
                title: AppStrings.removeList,
                description: AppStrings.removeListHelp,
              ),
              HelpItem(
                icon: Icons.shopping_cart,
                title: AppStrings.manageProducts,
                description: AppStrings.manageProductsHelp,
              ),
              SizedBox(height: AppDimensions.paddingMedium),
              TipsSection(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.close),
        ),
      ],
    );
  }
}

/// Função utilitária para mostrar o dialog de ajuda
class HelpDialogUtils {
  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const HelpDialog(),
    );
  }
}
