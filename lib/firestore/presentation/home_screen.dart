import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/listin.dart';
import 'package:flutter_firebase_firestore_second/presentation/produto_screen.dart';
import '../../authentication/services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Listin> listListins = [];
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // Método para obter a coleção de listins específica do usuário logado
  CollectionReference<Map<String, dynamic>>? get _userListinsCollection {
    final user = _authService.currentUser;
    if (user == null) return null;
    
    // Nova estrutura: users/{uid}/listins
    return firestore.collection('users').doc(user.uid).collection('listins');
  }

  @override
  void initState() {
    refresh();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Listin - Feira Colaborativa"),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (String value) async {
              switch (value) {
                case 'logout':
                  await _authService.signOut();
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/auth');
                  }
                  break;
                case 'delete_account':
                  _mostrarDialogRemocaoConta();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Sair'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete_account',
                child: Row(
                  children: [
                    Icon(Icons.delete_forever, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Remover Conta'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showFormModal();
        },
        child: const Icon(Icons.add),
      ),
      body: (listListins.isEmpty)
          ? const Center(
              child: Text(
                "Nenhuma lista ainda.\nVamos criar a primeira?",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : RefreshIndicator(
              onRefresh: () {
                return refresh();
              },
              child: ListView(
                children: List.generate(
                  listListins.length,
                  (index) {
                    Listin model = listListins[index];
                    return Dismissible(
                      key: ValueKey<Listin>(model),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 8.0),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                        ),
                      ),
                      onDismissed: (direction) {
                        remove(model);
                      },
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context, 
                            MaterialPageRoute(
                              builder: (context) => ProdutoScreen(listin: model)
                            ),
                          );
                        },
                        onLongPress: () {
                          showFormModal(model: model);
                        },
                        leading: const Icon(Icons.list_alt_rounded),
                        title: Text(model.name),
                       
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  showFormModal({Listin? model}) {
    // Labels à serem mostradas no Modal
    String labelTitle = "Adicionar Listin";
    String labelConfirmationButton = "Salvar";
    String labelSkipButton = "Cancelar";

    // Controlador do campo que receberá o nome do Listin
    TextEditingController nameController = TextEditingController();

    // Caso esteja editando
    if (model != null) {
      labelTitle = "Editando ${model.name}";
      nameController.text = model.name;
    }

    // Função do Flutter que mostra o modal na tela
    showModalBottomSheet(
      context: context,

      // Define que as bordas verticais serão arredondadas
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height,
          padding: const EdgeInsets.all(32.0),

          // Formulário com Título, Campo e Botões
          child: ListView(
            children: [
              Text(labelTitle, style: Theme.of(context).textTheme.headlineSmall),
              TextFormField(
                controller: nameController,
                decoration:
                    const InputDecoration(label: Text("Nome do Listin")),
              ),
              const SizedBox(
                height: 16,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(labelSkipButton),
                  ),
                  const SizedBox(
                    width: 16,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final userListins = _userListinsCollection;
                      if (userListins == null) {
                        print("❌ [SAVE] Usuário não logado, não é possível salvar listin");
                        return;
                      }

                      // Criar um objeto Listin com as infos
                      Listin listin = Listin(
                        id: const Uuid().v1(),
                        name: nameController.text,
                      );

                      // Usar id do model
                      if (model != null) {
                        listin.id = model.id;
                      }

                      // Salvar na subcoleção específica do usuário
                      userListins
                          .doc(listin.id)
                          .set(listin.toMap());

                      print("💾 [SAVE] Listin salvo: ${listin.name} para usuário ${_authService.currentUser?.email}");

                      // Atualizar a lista
                      refresh();

                      // Fechar o Modal
                      Navigator.pop(context);
                    },
                    child: Text(labelConfirmationButton),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  refresh() async {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      print("❌ [REFRESH] Usuário não logado, não é possível carregar listins");
      setState(() {
        listListins = [];
      });
      return;
    }

    List<Listin> temp = [];

    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await userListins.get();

      print("📋 [REFRESH] Carregando ${snapshot.docs.length} listins do usuário ${_authService.currentUser?.email}");

      for (var doc in snapshot.docs) {
        temp.add(Listin.fromMap(doc.data()));
      }

      setState(() {
        listListins = temp;
      });
    } catch (e) {
      print("❌ [REFRESH] Erro ao carregar listins: $e");
      setState(() {
        listListins = [];
      });
    }
  }

  void remove(Listin model) {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      print("❌ [REMOVE] Usuário não logado, não é possível remover listin");
      return;
    }

    userListins.doc(model.id).delete();
    print("🗑️ [REMOVE] Listin removido: ${model.name} do usuário ${_authService.currentUser?.email}");
    refresh();
  }

  // Método para mostrar dialog de remoção de conta com confirmação dupla
  void _mostrarDialogRemocaoConta() async {
    // PRIMEIRA CONFIRMAÇÃO: Aviso inicial
    final primeiraConfirmacao = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.orange.shade700, size: 24),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "Confirmar Remoção",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6,
              maxWidth: MediaQuery.of(context).size.width * 0.85,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.delete_forever,
                    size: 48,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Você realmente deseja remover sua conta?",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Esta ação não pode ser desfeita e você perderá:",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.list_alt, color: Colors.red.shade600, size: 18),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                "Todas as suas listas de compras",
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(Icons.account_circle, color: Colors.red.shade600, size: 18),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                "Seus dados pessoais",
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(Icons.history, color: Colors.red.shade600, size: 18),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                "Todo o histórico da conta",
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                foregroundColor: Colors.white,
              ),
              child: const Text("Continuar"),
            ),
          ],
        );
      },
    );

    // Se não confirmou na primeira etapa, cancelar
    if (primeiraConfirmacao != true) return;

    // SEGUNDA CONFIRMAÇÃO: Validação com senha
    final resultado = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // Não pode fechar clicando fora
      builder: (BuildContext context) {
        final TextEditingController senhaController = TextEditingController();
        final TextEditingController confirmacaoController = TextEditingController();
        bool isLoading = false;
        String? mensagemErro;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red.shade700, size: 24),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "CONFIRMAÇÃO FINAL",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade400, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.dangerous, color: Colors.red.shade800, size: 20),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                "ÚLTIMA CHANCE!\nEsta ação é IRREVERSÍVEL",
                                style: TextStyle(
                                  color: Colors.red.shade800,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Para confirmar a remoção permanente:",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "1. Digite sua senha atual:",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: senhaController,
                        obscureText: true,
                        enabled: !isLoading,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          labelText: "Senha atual",
                          hintText: "Digite sua senha",
                          prefixIcon: const Icon(Icons.lock, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, 
                            vertical: 10,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "2. Digite 'REMOVER' para confirmar:",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: confirmacaoController,
                        enabled: !isLoading,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          labelText: "Digite: REMOVER",
                          hintText: "REMOVER",
                          prefixIcon: const Icon(Icons.keyboard, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, 
                            vertical: 10,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      if (mensagemErro != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            border: Border.all(color: Colors.red.shade300),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red.shade700, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  mensagemErro!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () {
                    Navigator.of(context).pop(false); // Cancelar
                  },
                  child: const Text("Cancelar"),
                ),
                ElevatedButton(
                  onPressed: isLoading ? null : () async {
                    final senha = senhaController.text.trim();
                    final confirmacao = confirmacaoController.text.trim();
                    
                    if (senha.isEmpty) {
                      setState(() {
                        mensagemErro = "Digite sua senha para confirmar";
                      });
                      return;
                    }

                    if (confirmacao != "REMOVER") {
                      setState(() {
                        mensagemErro = "Digite exatamente 'REMOVER' para confirmar";
                      });
                      return;
                    }

                    setState(() {
                      isLoading = true;
                      mensagemErro = null;
                    });

                    final erro = await _authService.removerConta(senhaAtual: senha);
                    
                    setState(() {
                      isLoading = false;
                    });

                    if (erro != null) {
                      setState(() {
                        mensagemErro = erro;
                      });
                    } else {
                      // Sucesso - conta removida
                      Navigator.of(context).pop(true);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(140, 42),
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
                    : const Text(
                        "REMOVER CONTA",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                ),
              ],
            );
          },
        );
      },
    );

    // Se a conta foi removida com sucesso
    if (resultado == true && mounted) {
      // Mostrar mensagem de confirmação
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text("Conta removida com sucesso"),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      // Navegar para tela de autenticação
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/auth');
      }
    }
  }
}
