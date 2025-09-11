import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Utilitários para formatação de dados
class DateFormatter {
  /// Formata uma data para o formato brasileiro DD/MM/YYYY às HH:MM
  static String formatDate(DateTime? dateTime) {
    if (dateTime == null) return AppStrings.na;
    
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year.toString();
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    
    return '$day/$month/$year às $hour:$minute';
  }
}

/// Utilitários para logging
class Logger {
  /// Log de salvamento
  static void logSave(String message) {
    print('${LogTags.save} $message');
  }
  
  /// Log de atualização/refresh
  static void logRefresh(String message) {
    print('${LogTags.refresh} $message');
  }
  
  /// Log de remoção
  static void logRemove(String message) {
    print('${LogTags.remove} $message');
  }
  
  /// Log de erro
  static void logError(String message) {
    print('${LogTags.error} $message');
  }
  
  /// Log informativo
  static void logInfo(String message) {
    print('${LogTags.info} $message');
  }
}

/// Utilitários para validação
class ValidationUtils {
  /// Valida se um texto não está vazio
  static bool isNotEmpty(String? text) {
    return text != null && text.trim().isNotEmpty;
  }
  
  /// Valida formato de email
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  /// Valida se senha tem pelo menos 6 caracteres
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }
}

/// Utilitários para navegação
class NavigationUtils {
  /// Navega para uma nova tela
  static Future<T?> navigateTo<T>(BuildContext context, Widget page) {
    return Navigator.push<T>(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }
  
  /// Substitui a tela atual
  static Future<T?> navigateAndReplace<T>(BuildContext context, String routeName) {
    return Navigator.pushReplacementNamed<T, void>(context, routeName);
  }
  
  /// Volta para a tela anterior
  static void goBack(BuildContext context, [dynamic result]) {
    Navigator.pop(context, result);
  }
}

/// Utilitários para SnackBar
class SnackBarUtils {
  /// Mostra uma SnackBar de sucesso
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: AppDimensions.paddingSmall),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  /// Mostra uma SnackBar de erro
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: AppDimensions.paddingSmall),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.dangerDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  /// Mostra uma SnackBar informativa
  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Utilitários para diálogos
class DialogUtils {
  /// Mostra um diálogo de confirmação simples
  static Future<bool?> showConfirmationDialog(
    BuildContext context,
    String title,
    String content,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => NavigationUtils.goBack(context, false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => NavigationUtils.goBack(context, true),
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }
}
