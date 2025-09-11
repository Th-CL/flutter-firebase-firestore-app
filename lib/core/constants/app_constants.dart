import 'package:flutter/material.dart';

/// Constantes de strings da aplicação
class AppStrings {
  static const String appTitle = 'Listin - Feira Colaborativa';
  static const String emptyListMessage = 'Nenhuma lista ainda.\nVamos criar a primeira?';
  static const String addListin = 'Adicionar Listin';
  static const String editListin = 'Editando';
  static const String save = 'Salvar';
  static const String cancel = 'Cancelar';
  static const String close = 'Fechar';
  static const String confirm = 'Confirmar';
  static const String listinNameLabel = 'Nome do Listin';
  static const String user = 'Usuário';
  static const String notInformed = 'Não informado';
  static const String accountInfo = 'Informações da Conta';
  static const String verified = 'Verificado';
  static const String yes = 'Sim';
  static const String no = 'Não';
  static const String createdAt = 'Criado em';
  static const String lastLogin = 'Último login';
  static const String totalLists = 'Total de Listas';
  static const String yourShoppingLists = 'Suas listas de compras';
  static const String settings = 'Configurações';
  static const String appPreferences = 'Preferências do aplicativo';
  static const String helpSupport = 'Ajuda & Suporte';
  static const String helpCenter = 'Central de ajuda';
  static const String signOut = 'Sair da Conta';
  static const String removeAccount = 'Remover Conta';
  static const String irreversibleAction = 'Ação irreversível';
  static const String howToUse = 'Como usar o Listin:';
  static const String createList = 'Criar Lista';
  static const String editList = 'Editar Lista';
  static const String removeList = 'Remover Lista';
  static const String manageProducts = 'Gerenciar Produtos';
  static const String createListHelp = 'Toque no botão + para criar uma nova lista de compras.';
  static const String editListHelp = 'Mantenha pressionado sobre uma lista para editá-la.';
  static const String removeListHelp = 'Deslize uma lista para a esquerda para removê-la.';
  static const String manageProductsHelp = 'Toque em uma lista para adicionar e gerenciar produtos.';
  static const String usefulTips = 'Dicas Úteis';
  static const String tipsText = '• Use o recurso de ordenação para organizar seus produtos\n'
      '• Suas listas são sincronizadas automaticamente\n'
      '• Todas as suas informações ficam seguras na nuvem';
  static const String confirmRemoval = 'Confirmar Remoção';
  static const String removeAccountQuestion = 'Você realmente deseja remover sua conta?';
  static const String actionCannotBeUndone = 'Esta ação não pode ser desfeita e você perderá:';
  static const String allShoppingLists = 'Todas as suas listas de compras';
  static const String personalData = 'Seus dados pessoais';
  static const String accountHistory = 'Todo o histórico da conta';
  static const String continue_ = 'Continuar';
  static const String finalConfirmation = 'CONFIRMAÇÃO FINAL';
  static const String lastChance = 'ÚLTIMA CHANCE!\nEsta ação é IRREVERSÍVEL';
  static const String toConfirmRemoval = 'Para confirmar a remoção permanente:';
  static const String enterCurrentPassword = '1. Digite sua senha atual:';
  static const String typeRemove = '2. Digite \'REMOVER\' para confirmar:';
  static const String currentPassword = 'Senha atual';
  static const String enterYourPassword = 'Digite sua senha';
  static const String typeRemoveConfirm = 'Digite: REMOVER';
  static const String removeText = 'REMOVER';
  static const String removeAccountButton = 'REMOVER CONTA';
  static const String enterPasswordToConfirm = 'Digite sua senha para confirmar';
  static const String typeExactlyRemove = 'Digite exatamente \'REMOVER\' para confirmar';
  static const String accountRemovedSuccess = 'Conta removida com sucesso';
  static const String na = 'N/A';
  static const String uid = 'UID';
}

/// Constantes de dimensões e espaçamentos
class AppDimensions {
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 32.0;
  static const double borderRadius = 8.0;
  static const double borderRadiusLarge = 24.0;
  static const double iconSize = 18.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 40.0;
  static const double iconSizeXLarge = 48.0;
  static const double avatarRadius = 40.0;
  static const double avatarSize = 70.0;
  static const double infoRowWidth = 90.0;
  static const double maxDialogHeight = 0.6;
  static const double maxDialogWidth = 0.85;
  static const double maxFinalDialogHeight = 0.7;
}

/// Constantes de estilos de texto
class AppTextStyles {
  static const TextStyle headline = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
  );
  
  static const TextStyle title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );
  
  static const TextStyle subtitle = TextStyle(
    fontSize: 14,
  );
  
  static const TextStyle infoLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Colors.grey,
  );
  
  static const TextStyle infoValue = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
  
  static const TextStyle helpTitle = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 14,
  );
  
  static const TextStyle helpDescription = TextStyle(
    fontSize: 12,
  );
  
  static const TextStyle tipsTitle = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 14,
  );
  
  static const TextStyle tips = TextStyle(fontSize: 13);
  
  static const TextStyle warningText = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  
  static const TextStyle warningSubtext = TextStyle(fontSize: 13);
  
  static const TextStyle listItem = TextStyle(fontSize: 12);
  
  static const TextStyle finalWarning = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 12,
  );
  
  static const TextStyle confirmationText = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 13,
  );
  
  static const TextStyle stepText = TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 12,
  );
  
  static const TextStyle formText = TextStyle(fontSize: 14);
  
  static const TextStyle errorText = TextStyle(fontSize: 11);
  
  static const TextStyle buttonText = TextStyle(fontWeight: FontWeight.bold);
  
  static const TextStyle emptyState = TextStyle(fontSize: 18);
}

/// Constantes de cores
class AppColors {
  static const Color transparent = Colors.transparent;
  static Color warningOrange = Colors.orange.shade700;
  static Color warningLight = Colors.orange.shade50;
  static Color warningBorder = Colors.orange.shade300;
  static Color dangerRed = Colors.red.shade400;
  static Color dangerDark = Colors.red.shade700;
  static Color dangerLight = Colors.red.shade50;
  static Color dangerBorder = Colors.red.shade200;
  static Color successGreen = Colors.green.shade600;
  static Color successLight = Colors.green.shade100;
  static Color successDark = Colors.green.shade700;
  static Color infoBlue = Colors.blue.shade600;
  static Color infoLight = Colors.blue.shade50;
  static Color infoBorder = Colors.blue.shade200;
  static Color greyText = Colors.grey.shade600;
  static Color greyBackground = Colors.grey.shade50;
  static Color listIcon = Colors.blue.shade600;
}

/// Constantes de duração para animações
class AppDurations {
  static const Duration short = Duration(milliseconds: 300);
  static const Duration medium = Duration(milliseconds: 500);
  static const Duration long = Duration(milliseconds: 1000);
}

/// Constantes de logging
class LogTags {
  static const String save = '💾 [SAVE]';
  static const String refresh = '📋 [REFRESH]';
  static const String remove = '🗑️ [REMOVE]';
  static const String error = '❌';
  static const String info = 'ℹ️';
}
