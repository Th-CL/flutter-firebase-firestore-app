import 'package:flutter/material.dart';
import '../../firestore/presentation/home_screen.dart';
import '../services/auth_service.dart';
import '../services/snackbar.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _confirmaController = TextEditingController();
  final TextEditingController _nomeController = TextEditingController();

  final AuthService _authService = AuthService();

  bool isEntrando = true;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 5,
                    blurRadius: 7,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.network(
                      "https://github.com/ricarthlima/listin_assetws/raw/main/logo-icon.png",
                      height: 64,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        (isEntrando)
                            ? "Bem vindo ao Listin!"
                            : "Vamos começar?",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ),
                    Text(
                      (isEntrando)
                          ? "Faça login para entrar em sua conta."
                          : "Faça seu cadastro para começar.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Campo Nome (só no cadastro)
                    Visibility(
                      visible: !isEntrando,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nomeController,
                            decoration: const InputDecoration(
                              labelText: "Nome Completo",
                              prefixIcon: Icon(Icons.person),
                            ),
                            validator: (value) {
                              if (!isEntrando) {
                                if (value == null || value.length < 3) {
                                  return "Nome deve ter pelo menos 3 caracteres";
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    // Campo Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: "E-mail",
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "E-mail é obrigatório";
                        }
                        if (!value.contains('@')) {
                          return "E-mail inválido";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Campo Senha
                    TextFormField(
                      controller: _senhaController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Senha",
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return "Senha deve ter pelo menos 6 caracteres";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Campo Confirmar Senha (só no cadastro)
                    Visibility(visible: isEntrando, 
                    child: TextButton(onPressed: (){
                      esqueciMinhaSenha();
                    },
                     child: Text('Esqueceu a senha?')
                     ,)
                     ),
                    Visibility(
                      visible: !isEntrando,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _confirmaController,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: "Confirmar Senha",
                              prefixIcon: Icon(Icons.lock_outline),
                            ),
                            validator: (value) {
                              if (!isEntrando) {
                                if (value != _senhaController.text) {
                                  return "Senhas não coincidem";
                                }
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Botão Principal
                    ElevatedButton(
                      onPressed: _isLoading ? null : () {
                        botaoEnviarClicado();
                      },
                      child: _isLoading 
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            (isEntrando) ? "Entrar" : "Cadastrar",
                            style: const TextStyle(fontSize: 16),
                          ),
                    ),
                    // Botão Alternar
                    TextButton(
                      onPressed: _isLoading ? null : () {
                        setState(() {
                          isEntrando = !isEntrando;
                          _limparCampos();
                        });
                      },
                      child: Text(
                        (isEntrando)
                            ? "Ainda não tem conta?\nClique aqui para cadastrar."
                            : "Já tem uma conta?\nClique aqui para entrar",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void botaoEnviarClicado() {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      final senha = _senhaController.text;
      final nome = _nomeController.text.trim();

      // Método atual (recomendado - usa arquitetura completa)
      _processarAutenticacao(
        email: email,
        senha: senha,
        nome: nome,
      );

      // Para testar o novo método solicitado, descomente a linha abaixo:
      // if (isEntrando) _entrarUsuarioSimples(email: email, senha: senha);
    }
  }

  // Método helper para gerenciar loading
  void _setLoading(bool loading) {
    if (mounted) {
      setState(() {
        _isLoading = loading;
      });
    }
  }

  // Método unificado para processar autenticação
  void _processarAutenticacao({
    required String email,
    required String senha,
    String? nome,
  }) async {
    _setLoading(true);
    
    try {
      String? erro;
      
      if (isEntrando) {
        // Login
        erro = await _authService.entrarUsuario(
          email: email,
          password: senha,
        );
      } else {
        // Cadastro
        erro = await _authService.cadastrarUsuario(
          email: email,
          senha: senha,
          nome: nome ?? '',
        );
      }

      if (erro == null) {
        // Sucesso
        if (mounted) {
          SnackBarService.showSuccess(
            context,
            isEntrando ? "Login realizado com sucesso!" : "Conta criada com sucesso!",
          );
          
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        // Erro
        if (mounted) {
          SnackBarService.showError(context, erro);
        }
      }
    } finally {
      _setLoading(false);
    }
  }

  void _limparCampos() {
    _emailController.clear();
    _senhaController.clear();
    _confirmaController.clear();
    _nomeController.clear();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    _confirmaController.dispose();
    _nomeController.dispose();
    super.dispose();
  }



  void esqueciMinhaSenha() async {
    // Mostrar dialog para inserir email
    final resultado = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (BuildContext dialogContext) {
        final TextEditingController emailDialogController = 
            TextEditingController(text: _emailController.text.trim());
        bool isLoading = false;
        String? mensagemErro; // Para mostrar erros dentro do dialog

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.lock_reset, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  const Text("Recuperar Senha"),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Digite seu e-mail para receber as instruções de redefinição de senha:",
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailDialogController,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !isLoading,
                    decoration: InputDecoration(
                      labelText: "E-mail",
                      hintText: "Digite seu e-mail",
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                  ),
                  // Mostrar mensagem de erro dentro do dialog
                  if (mensagemErro != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        border: Border.all(color: Colors.red.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              mensagemErro!,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () {
                    Navigator.of(dialogContext).pop(null); // Cancelado
                  },
                  child: Text(
                    "Cancelar",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ),
                ElevatedButton(
                  onPressed: isLoading ? null : () async {
                    final email = emailDialogController.text.trim();
                    
                    if (email.isEmpty) {
                      setState(() {
                        mensagemErro = "Digite um e-mail válido";
                      });
                      return;
                    }

                    setState(() {
                      isLoading = true;
                      mensagemErro = null; // Limpar erro anterior
                    });

                    print("📧 Iniciando processo de redefinição para: $email");

                    final erro = await _authService.redefinicaoSenha(email: email);
                    
                    print("📋 Resultado recebido: erro='$erro'");
                    
                    setState(() {
                      isLoading = false;
                    });

                    if (erro != null) {
                      // Mostrar erro dentro do dialog
                      print("🔴 Mostrando erro no dialog: $erro");
                      setState(() {
                        mensagemErro = erro;
                      });
                    } else {
                      print("🟢 Sucesso! Fechando dialog...");
                      // Sucesso - fechar dialog e mostrar sucesso
                      Navigator.of(dialogContext).pop({
                        'erro': null,
                        'email': email,
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isLoading 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text("Enviar E-mail"),
                ),
              ],
            );
          },
        );
      },
    );

    // Processar resultado após o dialog fechar (apenas para sucesso)
    if (resultado != null && mounted) {
      final erro = resultado['erro'] as String?;
      final email = resultado['email'] as String;
      
      if (erro == null) {
        // Sucesso - mostrar mensagem verde
        SnackBarService.showSuccess(context, "E-mail de recuperação enviado para $email");
      }
    }
  }
}
