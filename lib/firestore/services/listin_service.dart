import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_utils.dart';
import '../../authentication/services/auth_service.dart';
import '../models/listin.dart';

/// Serviço responsável por gerenciar operações de listins
class ListinService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  /// Obtém a coleção de listins do usuário atual
  CollectionReference<Map<String, dynamic>>? get _userListinsCollection {
    final user = _authService.currentUser;
    if (user == null) return null;
    
    return _firestore.collection('users').doc(user.uid).collection('listins');
  }

  /// Carrega todos os listins do usuário atual
  Future<List<Listin>> loadListins() async {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      Logger.logError('[REFRESH] Usuário não logado, não é possível carregar listins');
      return [];
    }

    try {
      final snapshot = await userListins.get();
      Logger.logRefresh('Carregando ${snapshot.docs.length} listins do usuário ${_authService.currentUser?.email}');

      return snapshot.docs
          .map((doc) => Listin.fromMap(doc.data()))
          .toList();
    } catch (e) {
      Logger.logError('[REFRESH] Erro ao carregar listins: $e');
      return [];
    }
  }

  /// Salva um listin (criar ou atualizar)
  Future<bool> saveListin(Listin listin) async {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      Logger.logError('[SAVE] Usuário não logado, não é possível salvar listin');
      return false;
    }

    try {
      await userListins.doc(listin.id).set(listin.toMap());
      Logger.logSave('Listin salvo: ${listin.name} para usuário ${_authService.currentUser?.email}');
      return true;
    } catch (e) {
      Logger.logError('[SAVE] Erro ao salvar listin: $e');
      return false;
    }
  }

  /// Remove um listin
  Future<bool> removeListin(Listin listin) async {
    final userListins = _userListinsCollection;
    if (userListins == null) {
      Logger.logError('[REMOVE] Usuário não logado, não é possível remover listin');
      return false;
    }

    try {
      await userListins.doc(listin.id).delete();
      Logger.logRemove('Listin removido: ${listin.name} do usuário ${_authService.currentUser?.email}');
      return true;
    } catch (e) {
      Logger.logError('[REMOVE] Erro ao remover listin: $e');
      return false;
    }
  }

  /// Verifica se o usuário está logado
  bool get isUserLoggedIn => _authService.currentUser != null;

  /// Obtém o usuário atual
  get currentUser => _authService.currentUser;
}
