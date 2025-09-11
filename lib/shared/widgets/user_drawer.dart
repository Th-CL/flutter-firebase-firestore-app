import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../../authentication/services/auth_service.dart';
import '../../firestore/presentation/settings_screen.dart';
import 'info_widgets.dart';
import 'help_dialog.dart';
import 'account_removal_dialog.dart';

/// Drawer principal com informações e ações do usuário
class UserDrawer extends StatelessWidget {
  final User? user;
  final int listCount;
  final AuthService authService;
  
  const UserDrawer({
    super.key,
    required this.user,
    required this.listCount,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(context),
          AccountInfoSection(
            uid: user?.uid,
            isEmailVerified: user?.emailVerified,
            createdAt: user?.metadata.creationTime,
            lastSignIn: user?.metadata.lastSignInTime,
          ),
          const Divider(),
          ListsStatsSection(listCount: listCount),
          const Divider(),
          _buildSettingsItem(context),
          _buildHelpItem(context),
          const Divider(),
          _buildSignOutItem(context),
          _buildRemoveAccountItem(context),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return UserAccountsDrawerHeader(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withValues(alpha: 0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      accountName: Text(
        user?.displayName ?? AppStrings.user,
        style: AppTextStyles.title,
      ),
      accountEmail: Text(
        user?.email ?? AppStrings.notInformed,
        style: AppTextStyles.subtitle,
      ),
      currentAccountPicture: _buildAvatar(context),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    return CircleAvatar(
      backgroundColor: Colors.white,
      child: user?.photoURL != null
          ? ClipOval(
              child: Image.network(
                user!.photoURL!,
                width: AppDimensions.avatarSize,
                height: AppDimensions.avatarSize,
                fit: BoxFit.cover,
              ),
            )
          : Icon(
              Icons.person,
              size: AppDimensions.iconSizeLarge,
              color: Theme.of(context).primaryColor,
            ),
    );
  }

  Widget _buildSettingsItem(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.settings, color: Colors.grey),
      title: const Text(AppStrings.settings),
      subtitle: const Text(AppStrings.appPreferences),
      onTap: () => _navigateToSettings(context),
    );
  }

  Widget _buildHelpItem(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.help_outline, color: Colors.green),
      title: const Text(AppStrings.helpSupport),
      subtitle: const Text(AppStrings.helpCenter),
      onTap: () => _showHelpDialog(context),
    );
  }

  Widget _buildSignOutItem(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.logout, color: Colors.orange),
      title: const Text(AppStrings.signOut),
      onTap: () => _handleSignOut(context),
    );
  }

  Widget _buildRemoveAccountItem(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.delete_forever, color: Colors.red),
      title: const Text(AppStrings.removeAccount),
      subtitle: const Text(AppStrings.irreversibleAction),
      onTap: () => _handleRemoveAccount(context),
    );
  }

  void _navigateToSettings(BuildContext context) {
    NavigationUtils.goBack(context);
    NavigationUtils.navigateTo(context, const SettingsScreen());
  }

  void _showHelpDialog(BuildContext context) {
    NavigationUtils.goBack(context);
    HelpDialogUtils.show(context);
  }

  Future<void> _handleSignOut(BuildContext context) async {
    NavigationUtils.goBack(context);
    await authService.signOut();
    if (context.mounted) {
      NavigationUtils.navigateAndReplace(context, '/auth');
    }
  }

  void _handleRemoveAccount(BuildContext context) {
    NavigationUtils.goBack(context);
    AccountRemovalDialogUtils.show(context, authService);
  }
}
