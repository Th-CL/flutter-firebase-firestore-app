import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';

/// Widget reutilizável para exibir linhas de informação
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppDimensions.infoRowWidth,
            child: Text(
              '$label:',
              style: AppTextStyles.infoLabel,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.infoValue,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget para exibir informações da conta do usuário
class AccountInfoSection extends StatelessWidget {
  final String? uid;
  final bool? isEmailVerified;
  final DateTime? createdAt;
  final DateTime? lastSignIn;
  
  const AccountInfoSection({
    super.key,
    this.uid,
    this.isEmailVerified,
    this.createdAt,
    this.lastSignIn,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.info_outline),
      title: const Text(AppStrings.accountInfo),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimensions.paddingSmall),
          InfoRow(
            label: AppStrings.uid,
            value: uid ?? AppStrings.na,
          ),
          InfoRow(
            label: AppStrings.verified,
            value: isEmailVerified == true ? AppStrings.yes : AppStrings.no,
          ),
          InfoRow(
            label: AppStrings.createdAt,
            value: DateFormatter.formatDate(createdAt),
          ),
          InfoRow(
            label: AppStrings.lastLogin,
            value: DateFormatter.formatDate(lastSignIn),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
    );
  }
}

/// Widget para exibir estatísticas das listas
class ListsStatsSection extends StatelessWidget {
  final int listCount;
  
  const ListsStatsSection({
    super.key,
    required this.listCount,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.list_alt, color: AppColors.listIcon),
      title: Text('${AppStrings.totalLists}: $listCount'),
      subtitle: const Text(AppStrings.yourShoppingLists),
    );
  }
}
