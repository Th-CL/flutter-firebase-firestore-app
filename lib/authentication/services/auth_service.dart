import 'package:firebase_auth/firebase_auth.dart';
import '../../core/utils/app_utils.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream para monitorar mudanças de autenticação
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuário atual
  User? get currentUser => _auth.currentUser;

  // Método redefinicaoSenha - VERSÃO CORRIGIDA SEM API DEPRECIADA  
  Future<String?> redefinicaoSenha({required String email}) async {
    try {
      Logger.logInfo("Iniciando redefinição para: $email");
      
      // Tentativa direta de envio (método mais seguro conforme documentação)
      await _auth.sendPasswordResetEmail(email: email);
      Logger.logInfo("Email de redefinição enviado com sucesso!");
      return null; // Sucesso
    } catch (e) {
      Logger.logError("Erro ao enviar email de redefinição: $e");
      if (e.toString().contains('user-not-found')) {
        return "Email não encontrado. Verifique se o email está correto.";
      } else if (e.toString().contains('invalid-email')) {
        return "Email inválido. Verifique o formato do email.";
      } else {
        return "Erro ao enviar email de redefinição. Tente novamente.";
      }
    }
  }

  // Fazer login
  Future<String?> entrarUsuario({required String email, required String password}) async {
    try {
      Logger.logInfo("Tentando fazer login com: $email");
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      Logger.logInfo("Login realizado com sucesso!");
      return null;
    } catch (e) {
      Logger.logError("Erro ao fazer login: $e");
      if (e.toString().contains('user-not-found')) {
        return "Usuário não encontrado.";
      } else if (e.toString().contains('wrong-password')) {
        return "Senha incorreta.";
      } else if (e.toString().contains('invalid-email')) {
        return "Email inválido.";
      } else {
        return "Erro ao fazer login. Tente novamente.";
      }
    }
  }

  // Cadastrar usuário
  Future<String?> cadastrarUsuario({required String email, required String senha, required String nome}) async {
    try {
      Logger.logInfo("Cadastrando usuário: $email");
      
      // Criar a conta
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );

      // Atualizar o nome do usuário
      await userCredential.user!.updateDisplayName(nome);
      await userCredential.user!.reload();
      
      Logger.logInfo("Usuário cadastrado com sucesso!");
      return null;
    } catch (e) {
      Logger.logError("Erro ao cadastrar usuário: $e");
      if (e.toString().contains('email-already-in-use')) {
        return "Email já está em uso.";
      } else if (e.toString().contains('weak-password')) {
        return "Senha muito fraca.";
      } else if (e.toString().contains('invalid-email')) {
        return "Email inválido.";
      } else {
        return "Erro ao cadastrar usuário. Tente novamente.";
      }
    }
  }

  // Deslogar
  Future<void> signOut() async {
    try {
      Logger.logInfo("Fazendo logout do usuário");
      await _auth.signOut();
      Logger.logInfo("Logout realizado com sucesso!");
    } catch (e) {
      Logger.logError("Erro ao fazer logout: $e");
    }
  }

  // Atualizar nome do usuário  
  Future<String?> alterarNomeUsuario({required String nome}) async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        Logger.logInfo("Alterando nome do usuário para: $nome");
        await user.updateDisplayName(nome);
        await user.reload();
        Logger.logInfo("Nome alterado com sucesso!");
        return null;
      } catch (e) {
        Logger.logError("Erro ao alterar nome: $e");
        return "Erro ao alterar nome. Tente novamente.";
      }
    } else {
      Logger.logError("Usuário não está logado");
      return "Usuário não está logado.";
    }
  }

  // Atualizar email - MÉTODO ATUALIZADO PARA NOVA API
  Future<String?> alterarEmailUsuario({required String email}) async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        Logger.logInfo("Alterando email do usuário para: $email");
        // Usar o novo método recomendado
        await user.verifyBeforeUpdateEmail(email);
        Logger.logInfo("Verificação de email enviada com sucesso!");
        return null;
      } catch (e) {
        Logger.logError("Erro ao alterar email: $e");
        if (e.toString().contains('email-already-in-use')) {
          return "Email já está em uso.";
        } else if (e.toString().contains('invalid-email')) {
          return "Email inválido.";
        } else {
          return "Erro ao alterar email. Tente novamente.";
        }
      }
    } else {
      Logger.logError("Usuário não está logado");
      return "Usuário não está logado.";
    }
  }

  // Alterar senha
  Future<String?> alterarSenhaUsuario({required String senhaAtual, required String novaSenha}) async {
    User? user = _auth.currentUser;
    if (user != null && user.email != null) {
      try {
        Logger.logInfo("Alterando senha do usuário");
        
        // Reautenticar o usuário
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: senhaAtual,
        );
        await user.reauthenticateWithCredential(credential);

        // Atualizar a senha
        await user.updatePassword(novaSenha);
        Logger.logInfo("Senha alterada com sucesso!");
        return null;
      } catch (e) {
        Logger.logError("Erro ao alterar senha: $e");
        if (e.toString().contains('wrong-password')) {
          return "Senha atual incorreta.";
        } else if (e.toString().contains('weak-password')) {
          return "Nova senha muito fraca.";
        } else {
          return "Erro ao alterar senha. Tente novamente.";
        }
      }
    } else {
      Logger.logError("Usuário não está logado");
      return "Usuário não está logado.";
    }
  }

  // Remover conta
  Future<String?> removerConta({required String senha}) async {
    User? user = _auth.currentUser;
    if (user != null && user.email != null) {
      try {
        Logger.logInfo("Removendo conta do usuário");
        
        // Reautenticar o usuário
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: senha,
        );
        await user.reauthenticateWithCredential(credential);

        // Remover a conta
        await user.delete();
        Logger.logInfo("Conta removida com sucesso!");
        return null;
      } catch (e) {
        Logger.logError("Erro ao remover conta: $e");
        if (e.toString().contains('wrong-password')) {
          return "Senha incorreta.";
        } else {
          return "Erro ao remover conta. Tente novamente.";
        }
      }
    } else {
      Logger.logError("Usuário não está logado");
      return "Usuário não está logado.";
    }
  }

  // Reautenticar usuário (método auxiliar)
  Future<String?> reautenticar(String senha) async {
    User? user = _auth.currentUser;
    if (user != null && user.email != null) {
      try {
        Logger.logInfo("Reautenticando usuário");
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: senha,
        );
        await user.reauthenticateWithCredential(credential);
        Logger.logInfo("Reautenticação realizada com sucesso!");
        return null;
      } catch (e) {
        Logger.logError("Erro ao reautenticar: $e");
        if (e.toString().contains('wrong-password')) {
          return "Senha incorreta.";
        } else {
          return "Erro ao reautenticar. Tente novamente.";
        }
      }
    } else {
      Logger.logError("Usuário não está logado");
      return "Usuário não está logado.";
    }
  }

  // Atualizar email (alias para compatibilidade)
  Future<String?> atualizarEmail(String email) async {
    return await alterarEmailUsuario(email: email);
  }

  // Atualizar senha (alias para compatibilidade)
  Future<String?> atualizarSenha(String senhaAtual, String novaSenha) async {
    return await alterarSenhaUsuario(senhaAtual: senhaAtual, novaSenha: novaSenha);
  }

  // Atualizar nome (alias para compatibilidade)
  Future<String?> atualizarNome(String nome) async {
    return await alterarNomeUsuario(nome: nome);
  }
}
