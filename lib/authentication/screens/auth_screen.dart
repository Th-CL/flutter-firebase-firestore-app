import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../firestore/presentation/home_screen.dart';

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
                            ? "Ainda não tem conta?\\nClique aqui para cadastrar."
                            : "Já tem uma conta?\\nClique aqui para entrar",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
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
      String email = _emailController.text.trim();
      String senha = _senhaController.text;
      String nome = _nomeController.text.trim();

      setState(() {
        _isLoading = true;
      });

      if (isEntrando) {
        _entrarUsuario(email: email, senha: senha);
      } else {
        _criarUsuario(email: email, senha: senha, nome: nome);
      }
    }
  }

  void _entrarUsuario({required String email, required String senha}) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: senha,
      );
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String mensagem = "Erro ao fazer login";
      
      switch (e.code) {
        case 'user-not-found':
          mensagem = "Usuário não encontrado";
          break;
        case 'wrong-password':
          mensagem = "Senha incorreta";
          break;
        case 'invalid-email':
          mensagem = "E-mail inválido";
          break;
        case 'user-disabled':
          mensagem = "Usuário desabilitado";
          break;
        case 'too-many-requests':
          mensagem = "Muitas tentativas. Tente novamente mais tarde";
          break;
        default:
          mensagem = "Erro: \${e.message}";
      }
      
      _mostrarMensagem(mensagem);
    } catch (e) {
      _mostrarMensagem("Erro inesperado: \${e.toString()}");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _criarUsuario({required String email, required String senha, required String nome}) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: senha,
      );
      
      // Atualizar o nome do usuário
      await userCredential.user?.updateDisplayName(nome);
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String mensagem = "Erro ao criar conta";
      
      switch (e.code) {
        case 'weak-password':
          mensagem = "Senha muito fraca";
          break;
        case 'email-already-in-use':
          mensagem = "Este e-mail já está em uso";
          break;
        case 'invalid-email':
          mensagem = "E-mail inválido";
          break;
        case 'operation-not-allowed':
          mensagem = "Operação não permitida";
          break;
        default:
          mensagem = "Erro: \${e.message}";
      }
      
      _mostrarMensagem(mensagem);
    } catch (e) {
      _mostrarMensagem("Erro inesperado: \${e.toString()}");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _mostrarMensagem(String mensagem) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(mensagem),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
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
}
