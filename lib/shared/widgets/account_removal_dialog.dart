import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../../authentication/services/auth_service.dart';

/// Widget para exibir uma lista de itens que serão perdidos
class LossItem extends StatelessWidget {
  final IconData icon;
  final String text;
  
  const LossItem({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.dangerDark, size: AppDimensions.iconSize),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: AppTextStyles.listItem),
        ),
      ],
    );
  }
}

/// Widget para exibir aviso de perda de dados
class DataLossWarning extends StatelessWidget {
  const DataLossWarning({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        border: Border.all(color: AppColors.dangerBorder),
      ),
      child: const Column(
        children: [
          LossItem(
            icon: Icons.list_alt,
            text: AppStrings.allShoppingLists,
          ),
          SizedBox(height: 3),
          LossItem(
            icon: Icons.account_circle,
            text: AppStrings.personalData,
          ),
          SizedBox(height: 3),
          LossItem(
            icon: Icons.history,
            text: AppStrings.accountHistory,
          ),
        ],
      ),
    );
  }
}

/// Dialog de primeira confirmação para remoção de conta
class FirstConfirmationDialog extends StatelessWidget {
  const FirstConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning_amber, color: AppColors.warningOrange, size: AppDimensions.iconSizeMedium),
          const SizedBox(width: AppDimensions.paddingSmall),
          const Expanded(
            child: Text(
              AppStrings.confirmRemoval,
              style: AppTextStyles.title,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * AppDimensions.maxDialogHeight,
          maxWidth: MediaQuery.of(context).size.width * AppDimensions.maxDialogWidth,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.delete_forever,
                size: AppDimensions.iconSizeXLarge,
                color: AppColors.dangerRed,
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.removeAccountQuestion,
                style: AppTextStyles.warningText.copyWith(
                  color: Colors.grey.shade800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.actionCannotBeUndone,
                style: AppTextStyles.warningSubtext.copyWith(
                  color: AppColors.greyText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingSmall),
              const DataLossWarning(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => NavigationUtils.goBack(context, false),
          child: const Text(AppStrings.cancel),
        ),
        ElevatedButton(
          onPressed: () => NavigationUtils.goBack(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.warningOrange,
            foregroundColor: Colors.white,
          ),
          child: const Text(AppStrings.continue_),
        ),
      ],
    );
  }
}

/// Campo de formulário para a confirmação final
class ConfirmationField extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final String labelText;
  final String hintText;
  final IconData icon;
  final bool obscureText;
  
  const ConfirmationField({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.labelText,
    required this.hintText,
    required this.icon,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      enabled: !isLoading,
      style: AppTextStyles.formText,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        filled: true,
        fillColor: AppColors.greyBackground,
      ),
    );
  }
}

/// Widget para exibir mensagem de erro
class ErrorMessage extends StatelessWidget {
  final String message;
  
  const ErrorMessage({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingSmall),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        border: Border.all(color: AppColors.dangerBorder),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.dangerDark, size: AppDimensions.iconSize),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.errorText.copyWith(
                color: AppColors.dangerDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog de confirmação final para remoção de conta
class FinalConfirmationDialog extends StatefulWidget {
  final AuthService authService;
  
  const FinalConfirmationDialog({
    super.key,
    required this.authService,
  });

  @override
  State<FinalConfirmationDialog> createState() => _FinalConfirmationDialogState();
}

class _FinalConfirmationDialogState extends State<FinalConfirmationDialog> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning, color: AppColors.dangerDark, size: AppDimensions.iconSizeMedium),
          const SizedBox(width: AppDimensions.paddingSmall),
          const Expanded(
            child: Text(
              AppStrings.finalConfirmation,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * AppDimensions.maxFinalDialogHeight,
          maxWidth: MediaQuery.of(context).size.width * AppDimensions.maxDialogWidth,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFinalWarning(),
              const SizedBox(height: 12),
              const Text(
                AppStrings.toConfirmRemoval,
                style: AppTextStyles.confirmationText,
              ),
              const SizedBox(height: AppDimensions.paddingSmall),
              const Text(
                AppStrings.enterCurrentPassword,
                style: AppTextStyles.stepText,
              ),
              const SizedBox(height: 6),
              ConfirmationField(
                controller: _passwordController,
                isLoading: _isLoading,
                labelText: AppStrings.currentPassword,
                hintText: AppStrings.enterYourPassword,
                icon: Icons.lock,
                obscureText: true,
              ),
              const SizedBox(height: AppDimensions.paddingSmall),
              const Text(
                AppStrings.typeRemove,
                style: AppTextStyles.stepText,
              ),
              const SizedBox(height: 6),
              ConfirmationField(
                controller: _confirmationController,
                isLoading: _isLoading,
                labelText: AppStrings.typeRemoveConfirm,
                hintText: AppStrings.removeText,
                icon: Icons.keyboard,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: AppDimensions.paddingSmall),
                ErrorMessage(message: _errorMessage!),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => NavigationUtils.goBack(context, false),
          child: const Text(AppStrings.cancel),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleRemoveAccount,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.dangerDark,
            foregroundColor: Colors.white,
            minimumSize: const Size(140, 42),
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  AppStrings.removeAccountButton,
                  style: AppTextStyles.buttonText,
                ),
        ),
      ],
    );
  }

  Widget _buildFinalWarning() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        border: Border.all(color: AppColors.dangerDark, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.dangerous, color: AppColors.dangerDark, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              AppStrings.lastChance,
              style: AppTextStyles.finalWarning.copyWith(
                color: AppColors.dangerDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRemoveAccount() async {
    final password = _passwordController.text.trim();
    final confirmation = _confirmationController.text.trim();

    if (password.isEmpty) {
      setState(() {
        _errorMessage = AppStrings.enterPasswordToConfirm;
      });
      return;
    }

    if (confirmation != AppStrings.removeText) {
      setState(() {
        _errorMessage = AppStrings.typeExactlyRemove;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await widget.authService.removerConta(senha: password);

    setState(() {
      _isLoading = false;
    });

    if (error != null) {
      setState(() {
        _errorMessage = error;
      });
    } else {
      NavigationUtils.goBack(context, true);
    }
  }
}

/// Utilitários para mostrar os dialogs de remoção de conta
class AccountRemovalDialogUtils {
  static Future<void> show(BuildContext context, AuthService authService) async {
    // Primeira confirmação
    final firstConfirmation = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const FirstConfirmationDialog(),
    );

    if (firstConfirmation != true) return;

    // Segunda confirmação
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => FinalConfirmationDialog(authService: authService),
    );

    // Se a conta foi removida com sucesso
    if (result == true && context.mounted) {
      SnackBarUtils.showSuccess(context, AppStrings.accountRemovedSuccess);
      
      await Future.delayed(AppDurations.medium);
      if (context.mounted) {
        NavigationUtils.navigateAndReplace(context, '/auth');
      }
    }
  }
}
