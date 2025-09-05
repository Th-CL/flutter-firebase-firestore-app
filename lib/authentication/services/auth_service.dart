import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'snackbar.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream para monitorar mudanças de autenticação
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuário atual
  User? get currentUser => _auth.currentUser;

  // Fazer login
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthResult.success();
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_getErrorMessage(e));
    } catch (e) {
      return AuthResult.error("Erro inesperado: ${e.toString()}");
    }
  }

  // Criar usuário
  Future<AuthResult> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Atualizar o nome do usuário
      await userCredential.user?.updateDisplayName(displayName);
      
      return AuthResult.success();
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_getErrorMessageForRegistration(e));
    } catch (e) {
      return AuthResult.error("Erro inesperado: ${e.toString()}");
    }
  }

  // Fazer logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Obter mensagem de erro para login
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return "Usuário não encontrado";
      case 'wrong-password':
        return "Senha incorreta";
      case 'invalid-email':
        return "E-mail inválido";
      case 'user-disabled':
        return "Usuário desabilitado";
      case 'too-many-requests':
        return "Muitas tentativas. Tente novamente mais tarde";
      case 'invalid-credential':
        return "Credenciais inválidas";
      default:
        return "Erro: ${e.message}";
    }
  }

  // Obter mensagem de erro para cadastro
  String _getErrorMessageForRegistration(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return "Senha muito fraca";
      case 'email-already-in-use':
        return "Este e-mail já está em uso";
      case 'invalid-email':
        return "E-mail inválido";
      case 'operation-not-allowed':
        return "Operação não permitida";
      default:
        return "Erro: ${e.message}";
    }
  }
}

// Classe para representar o resultado da autenticação
class AuthResult {
  final bool isSuccess;
  final String? errorMessage;

  AuthResult._({required this.isSuccess, this.errorMessage});

  factory AuthResult.success() {
    return AuthResult._(isSuccess: true);
  }

  factory AuthResult.error(String message) {
    return AuthResult._(isSuccess: false, errorMessage: message);
  }
}

// Classe para controlar todo o fluxo de autenticação
class AuthController {
  final AuthService _authService = AuthService();
  
  // Método para processar login com navegação
  Future<void> processLogin({
    required BuildContext context,
    required String email,
    required String password,
    required VoidCallback onLoadingStart,
    required VoidCallback onLoadingEnd,
    required Widget homeScreen,
  }) async {
    onLoadingStart();
    
    final result = await _authService.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (result.isSuccess) {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => homeScreen),
        );
      }
    } else {
      if (context.mounted) {
        SnackBarService.showError(context, result.errorMessage ?? "Erro ao fazer login");
      }
    }

    onLoadingEnd();
  }

  // Método para processar cadastro com navegação
  Future<void> processRegistration({
    required BuildContext context,
    required String email,
    required String password,
    required String displayName,
    required VoidCallback onLoadingStart,
    required VoidCallback onLoadingEnd,
    required Widget homeScreen,
  }) async {
    onLoadingStart();
    
    final result = await _authService.createUserWithEmailAndPassword(
      email: email,
      password: password,
      displayName: displayName,
    );

    if (result.isSuccess) {
      if (context.mounted) {
        SnackBarService.showSuccess(context, "Conta criada com sucesso!");
        // Pequeno delay para mostrar a mensagem antes de navegar
        await Future.delayed(const Duration(milliseconds: 1500));
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => homeScreen),
          );
        }
      }
    } else {
      if (context.mounted) {
        SnackBarService.showError(context, result.errorMessage ?? "Erro ao criar conta");
      }
    }

    onLoadingEnd();
  }

  // Getter para acessar o AuthService
  AuthService get authService => _authService;

  // Método simplificado para processar autenticação baseado no tipo
  Future<void> processAuthentication({
    required BuildContext context,
    required String email,
    required String password,
    String? displayName,
    required bool isLogin,
    required VoidCallback onLoadingStart,
    required VoidCallback onLoadingEnd,
    required Widget homeScreen,
  }) async {
    onLoadingStart();
    
    final result = isLogin 
      ? await _authService.signInWithEmailAndPassword(
          email: email,
          password: password,
        )
      : await _authService.createUserWithEmailAndPassword(
          email: email,
          password: password,
          displayName: displayName ?? '',
        );

    if (result.isSuccess) {
      if (context.mounted) {
        if (!isLogin) {
          SnackBarService.showSuccess(context, "Conta criada com sucesso!");
          // Pequeno delay para mostrar a mensagem antes de navegar
          await Future.delayed(const Duration(milliseconds: 1500));
        }
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => homeScreen),
          );
        }
      }
    } else {
      if (context.mounted) {
        final errorMessage = isLogin 
          ? (result.errorMessage ?? "Erro ao fazer login")
          : (result.errorMessage ?? "Erro ao criar conta");
        SnackBarService.showError(context, errorMessage);
      }
    }

    onLoadingEnd();
  }
}

