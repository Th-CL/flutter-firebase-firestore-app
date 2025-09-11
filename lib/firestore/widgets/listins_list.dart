import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../../presentation/produto_screen.dart';
import '../models/listin.dart';

/// Widget para exibir um item da lista de listins
class ListinTile extends StatelessWidget {
  final Listin listin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  
  const ListinTile({
    super.key,
    required this.listin,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey<Listin>(listin),
      direction: DismissDirection.endToStart,
      background: _buildDeleteBackground(),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        onTap: () => _navigateToProducts(context),
        onLongPress: onEdit,
        leading: const Icon(Icons.list_alt_rounded),
        title: Text(listin.name),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      color: AppColors.dangerDark,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppDimensions.paddingSmall),
      child: const Icon(
        Icons.delete,
        color: Colors.white,
      ),
    );
  }

  void _navigateToProducts(BuildContext context) {
    NavigationUtils.navigateTo(
      context,
      ProdutoScreen(listin: listin),
    );
  }
}

/// Widget para exibir a lista completa de listins
class ListinsList extends StatelessWidget {
  final List<Listin> listins;
  final Function(Listin) onEdit;
  final Function(Listin) onDelete;
  final Future<void> Function() onRefresh;
  
  const ListinsList({
    super.key,
    required this.listins,
    required this.onEdit,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        itemCount: listins.length,
        itemBuilder: (context, index) {
          final listin = listins[index];
          return ListinTile(
            listin: listin,
            onEdit: () => onEdit(listin),
            onDelete: () => onDelete(listin),
          );
        },
      ),
    );
  }
}

/// Widget para estado vazio
class EmptyListinsState extends StatelessWidget {
  const EmptyListinsState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.list_alt,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: AppDimensions.paddingMedium),
          Text(
            AppStrings.emptyListMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.emptyState,
          ),
        ],
      ),
    );
  }
}
