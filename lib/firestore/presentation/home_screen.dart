import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/listin.dart';
import '../../presentation/produto_screen.dart';
import '../../authentication/services/auth_service.dart';
import '../../core/utils/app_utils.dart';
import '../../shared/widgets/user_drawer.dart';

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
      ),
      drawer: UserDrawer(
        user: _authService.currentUser,
        listCount: listListins.length,
        authService: _authService,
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
                        // Removido subtitle com ID
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  void showFormModal({Listin? model}) {
    // Labels que mudam dependendo se é um novo Listin ou uma edição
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height,
          padding: const EdgeInsets.all(32.0),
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
                      // Criar um objeto Listin com as infos
                      Listin listin = Listin(
                        id: model?.id ?? const Uuid().v1(),
                        name: nameController.text,
                      );

                      // Salvar no Firestore
                      save(listin);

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

  Future<void> refresh() async {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      Logger.logError("Usuário não está logado.");
      return;
    }

    Logger.logRefresh("Carregando listins do usuário ${_authService.currentUser?.email}");
    
    QuerySnapshot<Map<String, dynamic>> snapshot = await userListins.get();
    
    listListins.clear();
    
    for (var doc in snapshot.docs) {
      Listin listin = Listin.fromMap(doc.data());
      listListins.add(listin);
    }

    setState(() {});
  }

  Future<void> save(Listin listin) async {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      Logger.logError("Usuário não está logado.");
      return;
    }

    await userListins.doc(listin.id).set(listin.toMap());
    await refresh();
  }

  Future<void> remove(Listin listin) async {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      Logger.logError("Usuário não está logado.");
      return;
    }

    await userListins.doc(listin.id).delete();
    await refresh();
  }
}
