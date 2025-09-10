import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_firestore_second/firestore/helpers/enum_order.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_firebase_firestore_second/firestore/models/listin.dart';
import 'package:flutter_firebase_firestore_second/model/produto.dart';
import 'widgets/list_tile_produto.dart';
import 'package:flutter_firebase_firestore_second/authentication/services/auth_service.dart';

class ProdutoScreen extends StatefulWidget {
  final Listin listin;
  const ProdutoScreen({super.key, required this.listin});

  @override
  State<ProdutoScreen> createState() => _ProdutoScreenState();
}

class _ProdutoScreenState extends State<ProdutoScreen> {
  List<Produto> listaProdutosPlanejados = [];

  List<Produto> listaProdutosPegos = [];

   FirebaseFirestore firestore = FirebaseFirestore.instance;
   final AuthService _authService = AuthService();

 OrdemProduto ordem = OrdemProduto.name;
 bool isDecrescente = false;

 late StreamSubscription listener;

  // Método para obter a coleção de produtos específica do usuário e listin
  CollectionReference<Map<String, dynamic>>? get _userProductsCollection {
    final user = _authService.currentUser;
    if (user == null) return null;
    
    // Nova estrutura: users/{uid}/listins/{listinId}/produtos
    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('listins')
        .doc(widget.listin.id)
        .collection('produtos');
  }

   @override
  void initState() {
   setuplisteners();
    super.initState();
  }

@override
  void dispose() {
    listener.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.listin.name),
            Text(
              "Ordenado por ${_getOrdemTexto()}${isDecrescente ? ' ↓' : ' ↑'}",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<dynamic>(
            icon: Icon(Icons.sort),
            tooltip: "Opções de ordenação",
          itemBuilder: (context) {
            return [
              PopupMenuItem(
                value: OrdemProduto.name,
                child: Row(
                  children: [
                    Icon(Icons.text_fields, size: 20),
                    SizedBox(width: 8),
                    Text("Ordenar por Nome"),
                    if (ordem == OrdemProduto.name) ...[
                      Spacer(),
                      Icon(Icons.check, color: Colors.green, size: 20),
                    ],
                  ],
                ),
              ),
              PopupMenuItem(
                value: OrdemProduto.price,
                child: Row(
                  children: [
                    Icon(Icons.attach_money, size: 20),
                    SizedBox(width: 8),
                    Text("Ordenar por Preço"),
                    if (ordem == OrdemProduto.price) ...[
                      Spacer(),
                      Icon(Icons.check, color: Colors.green, size: 20),
                    ],
                  ],
                ),
              ),
              PopupMenuItem(
                value: OrdemProduto.amount,
                child: Row(
                  children: [
                    Icon(Icons.numbers, size: 20),
                    SizedBox(width: 8),
                    Text("Ordenar por Quantidade"),
                    if (ordem == OrdemProduto.amount) ...[
                      Spacer(),
                      Icon(Icons.check, color: Colors.green, size: 20),
                    ],
                  ],
                ),
              ),
              const PopupMenuDivider(),
              CheckedPopupMenuItem(
                value: "decrescente",
                checked: isDecrescente,
                child: Row(
                  children: [
                    Icon(isDecrescente ? Icons.arrow_downward : Icons.arrow_upward, size: 20),
                    SizedBox(width: 8),
                    Text(isDecrescente ? "Ordem Decrescente" : "Ordem Crescente"),
                  ],
                ),
              ),
            ];
          },
          onSelected: (value) {
            setState(() {
              if (value == "decrescente") {
                isDecrescente = !isDecrescente;
              } else {
                ordem = value as OrdemProduto;
              }
            });
            ordenarListas();
          },
        )
      ],),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showFormModal();
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await refresh();
        },
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                children: [
                  Text(
                    "R\$${calcularPrecoPegos()}",
                    style: const TextStyle(fontSize: 42),
                  ),
                  const Text(
                    "total previsto para essa compra",
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Divider(thickness: 2),
            ),
            const Text(
              "Produtos Planejados",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Column(
              children: List.generate(listaProdutosPlanejados.length, (index) {
                Produto produto = listaProdutosPlanejados[index];
                return ListTileProduto(
                  produto: produto,
                  isComprado: false,
                  showModal: showFormModal,
                  iconClick: alternarComprado,
                  deleteClick: removerProduto,
                );
              }),
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Divider(thickness: 2),
            ),
            const Text(
              "Produtos Comprados",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Column(
              children: List.generate(listaProdutosPegos.length, (index) {
                Produto produto = listaProdutosPegos[index];
                return ListTileProduto(
                  produto: produto,
                  isComprado: true,
                  showModal: showFormModal,
                  iconClick: alternarComprado,
                  deleteClick: removerProduto,
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  showFormModal({Produto? model}) {
    // Labels à serem mostradas no Modal
    String labelTitle = "Adicionar Produto";
    String labelConfirmationButton = "Salvar";
    String labelSkipButton = "Cancelar";

    // Controlador dos campos do produto
    TextEditingController nameController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    TextEditingController priceController = TextEditingController();

    bool isComprado = false;

    // Caso esteja editando
    if (model != null) {
      labelTitle = "Editando ${model.name}";
      nameController.text = model.name;

      if (model.price != null) {
        priceController.text = model.price.toString();
      }

      if (model.amount != null) {
        amountController.text = model.amount.toString();
      }

      isComprado = model.isComprado;
    }

    // Função do Flutter que mostra o modal na tela
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // Define que as bordas verticais serão arredondadas
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(32),
        ),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          padding: const EdgeInsets.all(32.0),

          // Formulário com Título, Campo e Botões
          child: ListView(
            children: [
              Text(labelTitle, style: Theme.of(context).textTheme.headlineSmall),
              TextFormField(
                controller: nameController,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  label: Text("Nome do Produto*"),
                  icon: Icon(Icons.abc_rounded),
                ),
              ),
              const SizedBox(
                height: 16,
              ),
              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: false,
                  decimal: false,
                ),
                decoration: const InputDecoration(
                  label: Text("Quantidade"),
                  icon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(
                height: 16,
              ),
              TextFormField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: false,
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  label: Text("Preço"),
                  icon: Icon(Icons.attach_money_rounded),
                ),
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
                      // Criar um objeto Produto com as infos
                      Produto produto = Produto(
                        id: const Uuid().v1(),
                        name: nameController.text,
                        isComprado: isComprado,
                      );

                      // Usar id do model
                      if (model != null) {
                        produto.id = model.id;
                      }

                      if (amountController.text != "") {
                        produto.amount = double.parse(amountController.text);
                      }

                      if (priceController.text != "") {
                        produto.price = double.parse(priceController.text);
                      }

                      // Salvar no Firestore - Nova estrutura baseada em usuário
                      final userProducts = _userProductsCollection;
                      if (userProducts == null) {
                        print("❌ [PRODUTO] Usuário não logado, não é possível salvar produto");
                        return;
                      }

                      userProducts
                          .doc(produto.id)
                          .set(produto.toMap());

                      print("💾 [PRODUTO] Produto salvo: ${produto.name} para usuário ${_authService.currentUser?.email}");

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
    final userProducts = _userProductsCollection;
    if (userProducts == null) {
      print("❌ [PRODUTO REFRESH] Usuário não logado, não é possível carregar produtos");
      setState(() {
        listaProdutosPlanejados = [];
        listaProdutosPegos = [];
      });
      return;
    }

    // Buscar todos os produtos de uma vez e filtrar localmente
    List<Produto> todosProdutos = await buscarTodosProdutos();
    
    setState(() {
      listaProdutosPlanejados = todosProdutos.where((p) => !p.isComprado).toList();
      listaProdutosPegos = todosProdutos.where((p) => p.isComprado).toList();
    });
    
    // Aplicar ordenação após carregar os dados
    ordenarListas();
  }

  Future<List<Produto>> buscarTodosProdutos() async {
    final userProducts = _userProductsCollection;
    if (userProducts == null) {
      print("❌ [BUSCAR PRODUTOS] Usuário não logado");
      return [];
    }

    List<Produto> temp = [];
    
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await userProducts.get();
      
      print("📋 [PRODUTOS] Carregando ${snapshot.docs.length} produtos do listin ${widget.listin.name}");
        
      for (var doc in snapshot.docs) {
        temp.add(Produto.fromMap(doc.data()));
      }
    } catch (e) {
      print("❌ [PRODUTOS] Erro ao carregar produtos: $e");
    }
    
    return temp;
  }

  Future<List<Produto>> filtrarProdutos(bool isComprado) async {
    final userProducts = _userProductsCollection;
    if (userProducts == null) {
      print("❌ [FILTRAR PRODUTOS] Usuário não logado");
      return [];
    }

    List<Produto> temp = [];
    
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await userProducts
          .where('isComprado', isEqualTo: isComprado)
          .get();
          
      for (var doc in snapshot.docs) {
        temp.add(Produto.fromMap(doc.data()));
      }
    } catch (e) {
      print("❌ [FILTRAR PRODUTOS] Erro: $e");
    }
    
    return temp;
  }

  alternarComprado(Produto produto) async {
    final userProducts = _userProductsCollection;
    if (userProducts == null) {
      print("❌ [ALTERNAR COMPRADO] Usuário não logado");
      return;
    }

    produto.isComprado = !produto.isComprado;

    try {
      await userProducts
          .doc(produto.id)
          .update({'isComprado': produto.isComprado});

      print("🔄 [ALTERNAR] Produto ${produto.name} - comprado: ${produto.isComprado}");

      // Atualizar a interface para refletir a mudança no valor total
      refresh();
    } catch (e) {
      print("❌ [ALTERNAR COMPRADO] Erro: $e");
    }
  }

  ordenarListas() {
    setState(() {
      listaProdutosPlanejados.sort((a, b) => compararProdutos(a, b));
      listaProdutosPegos.sort((a, b) => compararProdutos(a, b));
    });
  }

  int compararProdutos(Produto a, Produto b) {
    int comparacao = 0;
    
    switch (ordem) {
      case OrdemProduto.name:
        comparacao = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        break;
      case OrdemProduto.price:
        double precoA = a.price ?? 0;
        double precoB = b.price ?? 0;
        comparacao = precoA.compareTo(precoB);
        break;
      case OrdemProduto.amount:
        double quantA = a.amount ?? 0;
        double quantB = b.amount ?? 0;
        comparacao = quantA.compareTo(quantB);
        break;
    }
    
    return isDecrescente ? -comparacao : comparacao;
  }

  String _getOrdemTexto() {
    switch (ordem) {
      case OrdemProduto.name:
        return "Nome";
      case OrdemProduto.price:
        return "Preço";
      case OrdemProduto.amount:
        return "Quantidade";
    }
  }
  
  setuplisteners(){
     final userProducts = _userProductsCollection;
     if (userProducts == null) {
       print("❌ [LISTENER] Usuário não logado, não é possível configurar listener");
       return;
     }

     listener = userProducts
        .snapshots()
        .listen(
      (snapshot) {
        print("🔄 [LISTENER] Dados alterados! Atualizando lista de produtos...");
        // Atualizar a lista quando houver mudanças no Firestore
        refresh();
      }
    );
  }
  removerProduto(Produto produto) async {
    final userProducts = _userProductsCollection;
    if (userProducts == null) {
      print("❌ [REMOVER PRODUTO] Usuário não logado");
      return;
    }

    try {
      await userProducts
          .doc(produto.id)
          .delete();
      
      print("🗑️ [REMOVER] Produto removido: ${produto.name}");
    } catch (e) {
      print("❌ [REMOVER PRODUTO] Erro: $e");
    }
  }
double calcularPrecoPegos() {
    double total = 0;
    for (Produto produto in listaProdutosPegos) {
        if (produto.amount != null && produto.price != null) {
            total += (produto.amount! * produto.price!);
        }
    }
    return total;
}
}
