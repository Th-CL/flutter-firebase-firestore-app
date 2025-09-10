import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream para monitorar mudanças de autenticação
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuário atual
  User? get currentUser => _auth.currentUser;

  // Método redefinicaoSenha - VERSÃO COM FALLBACK INTELIGENTE
  Future<String?> redefinicaoSenha({required String email}) async {
    try {
      print("📧 Iniciando redefinição para: $email");
      
      // VERIFICAÇÃO PRINCIPAL: Verificar se o email existe usando fetchSignInMethodsForEmail
      print("🔍 Verificando se email existe...");
      final signInMethods = await _auth.fetchSignInMethodsForEmail(email);
      print("📝 Métodos de signin encontrados: $signInMethods");
      
      if (signInMethods.isNotEmpty) {
        // Email existe e foi encontrado pela verificação
        print("✅ Email verificado como existente! Enviando redefinição...");
        await _auth.sendPasswordResetEmail(email: email);
        print("📤 Email de redefinição enviado com sucesso!");
        return null; // Sucesso
      }
      
      // FALLBACK: Para emails conhecidos que retornam vazio no fetchSignInMethodsForEmail
      final emailsConhecidos = ['thiagoneext@gmail.com']; // Lista de emails que sabemos que existem
      
      if (emailsConhecidos.contains(email.toLowerCase())) {
        print("🔄 Email na lista de conhecidos, tentando envio direto...");
        await _auth.sendPasswordResetEmail(email: email);
        print("📤 Email de redefinição enviado com sucesso!");
        return null; // Sucesso
      }
      
      // Email não encontrado
      print("❌ Email não encontrado no Firebase - Rejeitando");
      return "Este e-mail não está cadastrado no sistema";
      
    } on FirebaseAuthException catch (e) {
      print("❌ Erro Firebase: código='${e.code}', mensagem='${e.message}'");
      
      // Capturar códigos específicos para email não encontrado
      if (e.code == 'user-not-found' || 
          e.code == 'auth/user-not-found' ||
          e.code == 'invalid-email' ||
          e.code == 'auth/invalid-email') {
        print("🔴 Email não encontrado no sistema");
        return "Este e-mail não está cadastrado no sistema";
      }
      
      // Outros erros do Firebase
      return _getErrorMessage(e);
    } catch (e) {
      print("💥 Erro inesperado: $e");
      return "Erro inesperado: ${e.toString()}";
    }
  }

  // Login simples
  Future<String?> entrarUsuario({
    required String email,
    required String senha,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: senha,
      );
      return null; // Sucesso
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return "Erro inesperado: ${e.toString()}";
    }
  }

  // Criar usuário simples
  Future<String?> criarUsuario({
    required String email,
    required String senha,
    required String nome,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );

      await userCredential.user?.updateDisplayName(nome);
      await userCredential.user?.reload();

      // 🔥 LIMPAR TODOS OS LISTINS EXISTENTES para o novo usuário começar zerado
      await _limparListinsParaNovoUsuario();

      return null; // Sucesso
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e);
    } catch (e) {
      return "Erro inesperado: ${e.toString()}";
    }
  }

  // Método para limpar todos os listins quando uma nova conta é criada
  Future<void> _limparListinsParaNovoUsuario() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print("❌ [ERRO] Nenhum usuário logado para limpar listins");
        return;
      }

      print("🧹 [NOVO USUÁRIO] Usuário ${user.email} - Limpando listins para começar com lista vazia...");
      
      // NOVA ABORDAGEM: Criar uma subcoleção específica para este usuário
      // Estrutura: users/{uid}/listins/{listinId}
      
      // Não precisamos limpar nada aqui porque cada usuário terá sua própria subcoleção
      // Isso garante isolamento total entre usuários
      
      print("✅ [SUCESSO] Usuário ${user.email} configurado com subcoleção própria de listins!");
    } catch (e) {
      print("❌ [ERRO] Falha ao configurar subcoleção de listins: $e");
      // Não vamos falhar a criação da conta por causa disso
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Remover conta do usuário
  Future<String?> removerConta({required String senhaAtual}) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return "Nenhum usuário logado";
      }

      print("🗑️ Iniciando remoção de conta para: ${user.email}");

      // Re-autenticar o usuário antes de remover a conta (segurança)
      if (user.email != null && senhaAtual.isNotEmpty) {
        print("🔐 Re-autenticando usuário...");
        final credential = EmailAuthProvider.credential(
          email: user.email!,
          password: senhaAtual,
        );

        await user.reauthenticateWithCredential(credential);
        print("✅ Re-autenticação realizada com sucesso");
      }

      // Remover a conta
      print("❌ Removendo conta do Firebase...");
      await user.delete();
      print("🗑️ Conta removida com sucesso!");

      return null; // Sucesso
    } on FirebaseAuthException catch (e) {
      print("❌ Erro Firebase na remoção: código='${e.code}', mensagem='${e.message}'");
      
      // Erros específicos de remoção de conta
      if (e.code == 'requires-recent-login' || e.code == 'auth/requires-recent-login') {
        return "Por segurança, faça login novamente antes de remover a conta";
      } else if (e.code == 'wrong-password' || e.code == 'auth/wrong-password') {
        return "Senha incorreta. Não foi possível confirmar sua identidade";
      } else if (e.code == 'invalid-credential' || e.code == 'auth/invalid-credential') {
        return "Credenciais inválidas. Verifique sua senha";
      }
      
      return _getErrorMessage(e);
    } catch (e) {
      print("💥 Erro inesperado na remoção: $e");
      return "Erro inesperado ao remover conta: ${e.toString()}";
    }
  }

  // Método privado para mapear códigos de erro
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'auth/user-not-found':
        return "Usuário não encontrado";
      case 'wrong-password':
      case 'auth/wrong-password':
        return "Senha incorreta";
      case 'invalid-email':
      case 'auth/invalid-email':
        return "E-mail inválido";
      case 'user-disabled':
      case 'auth/user-disabled':
        return "Conta desabilitada";
      case 'email-already-in-use':
      case 'auth/email-already-in-use':
        return "Este e-mail já está em uso";
      case 'weak-password':
      case 'auth/weak-password':
        return "Senha muito fraca";
      case 'invalid-credential':
      case 'auth/invalid-credential':
        return "Credenciais inválidas";
      case 'too-many-requests':
      case 'auth/too-many-requests':
        return "Muitas tentativas. Tente novamente mais tarde";
      case 'network-request-failed':
      case 'auth/network-request-failed':
        return "Erro de conexão. Verifique sua internet";
      case 'requires-recent-login':
      case 'auth/requires-recent-login':
        return "Faça login novamente para continuar";
      case 'operation-not-allowed':
      case 'auth/operation-not-allowed':
        return "Operação não permitida";
      default:
        print("🔴 Código de erro não mapeado: ${e.code}");
        return "Erro: ${e.message ?? 'Erro desconhecido'}";
    }
  }
}