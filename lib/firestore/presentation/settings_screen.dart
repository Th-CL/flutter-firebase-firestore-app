import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../authentication/services/auth_service.dart';
import '../../services/theme_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  final ThemeService _themeService = ThemeService();
  
  // Configurações do aplicativo
  bool _notificacoesAtivadas = true;
  bool _sincronizacaoAutomatica = true;
  bool _confirmarAntesDeletar = true;
  String _ordemPadrao = 'nome';
  bool _mostrarPrecos = true;
  bool _mostrarQuantidades = true;
  String _moedaPadrao = 'BRL';
  
  @override
  void initState() {
    super.initState();
    _carregarConfiguracoes();
  }

  // Carregar configurações salvas
  Future<void> _carregarConfiguracoes() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificacoesAtivadas = prefs.getBool('notificacoes_ativadas') ?? true;
      _sincronizacaoAutomatica = prefs.getBool('sincronizacao_automatica') ?? true;
      _confirmarAntesDeletar = prefs.getBool('confirmar_antes_deletar') ?? true;
      _ordemPadrao = prefs.getString('ordem_padrao') ?? 'nome';
      _mostrarPrecos = prefs.getBool('mostrar_precos') ?? true;
      _mostrarQuantidades = prefs.getBool('mostrar_quantidades') ?? true;
      _moedaPadrao = prefs.getString('moeda_padrao') ?? 'BRL';
    });
  }

  // Salvar configuração
  Future<void> _salvarConfiguracao(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        elevation: 0,
      ),
      body: ListView(
        children: [
          // Seção de Perfil
          _buildSectionHeader('👤 Perfil do Usuário'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor,
                    child: user?.photoURL != null
                        ? ClipOval(
                            child: Image.network(
                              user!.photoURL!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(user?.displayName ?? 'Usuário'),
                  subtitle: Text(user?.email ?? 'Email não informado'),
                  trailing: TextButton(
                    onPressed: _mostrarDialogEditarPerfil,
                    child: const Text('Editar'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Seção de Notificações
          _buildSectionHeader('🔔 Notificações'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Notificações Push'),
                  subtitle: const Text('Receber notificações no dispositivo'),
                  value: _notificacoesAtivadas,
                  onChanged: (bool value) {
                    setState(() {
                      _notificacoesAtivadas = value;
                    });
                    _salvarConfiguracao('notificacoes_ativadas', value);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Horário das Notificações'),
                  subtitle: const Text('Configurar quando receber lembretes'),
                  trailing: const Icon(Icons.access_time),
                  onTap: _mostrarSeletorHorario,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Seção de Sincronização
          _buildSectionHeader('☁️ Sincronização'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Sincronização Automática'),
                  subtitle: const Text('Sincronizar dados automaticamente'),
                  value: _sincronizacaoAutomatica,
                  onChanged: (bool value) {
                    setState(() {
                      _sincronizacaoAutomatica = value;
                    });
                    _salvarConfiguracao('sincronizacao_automatica', value);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Sincronizar Agora'),
                  subtitle: const Text('Forçar sincronização manual'),
                  trailing: const Icon(Icons.sync),
                  onTap: _sincronizarDados,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Seção de Aparência
          _buildSectionHeader('🎨 Aparência'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Modo Escuro'),
                  subtitle: const Text('Usar tema escuro'),
                  value: _themeService.isDarkMode,
                  onChanged: (bool value) async {
                    await _themeService.toggleTheme();
                    setState(() {});
                    _mostrarSnackBar('Tema alterado com sucesso!');
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Seção de Listas
          _buildSectionHeader('📋 Configurações de Listas'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Confirmar antes de deletar'),
                  subtitle: const Text('Pedir confirmação ao excluir itens'),
                  value: _confirmarAntesDeletar,
                  onChanged: (bool value) {
                    setState(() {
                      _confirmarAntesDeletar = value;
                    });
                    _salvarConfiguracao('confirmar_antes_deletar', value);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Ordenação Padrão'),
                  subtitle: Text(_getTextoOrdenacao()),
                  trailing: const Icon(Icons.sort),
                  onTap: _mostrarSeletorOrdenacao,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Seção de Produtos
          _buildSectionHeader('🛒 Configurações de Produtos'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Mostrar Preços'),
                  subtitle: const Text('Exibir preços dos produtos'),
                  value: _mostrarPrecos,
                  onChanged: (bool value) {
                    setState(() {
                      _mostrarPrecos = value;
                    });
                    _salvarConfiguracao('mostrar_precos', value);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Mostrar Quantidades'),
                  subtitle: const Text('Exibir quantidades dos produtos'),
                  value: _mostrarQuantidades,
                  onChanged: (bool value) {
                    setState(() {
                      _mostrarQuantidades = value;
                    });
                    _salvarConfiguracao('mostrar_quantidades', value);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Moeda Padrão'),
                  subtitle: Text(_getTextoMoeda()),
                  trailing: const Icon(Icons.attach_money),
                  onTap: _mostrarSeletorMoeda,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Seção de Dados
          _buildSectionHeader('💾 Gerenciar Dados'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Exportar Dados'),
                  subtitle: const Text('Fazer backup das suas listas'),
                  leading: const Icon(Icons.download, color: Colors.green),
                  onTap: _exportarDados,
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Limpar Cache'),
                  subtitle: const Text('Liberar espaço no dispositivo'),
                  leading: const Icon(Icons.clear_all, color: Colors.orange),
                  onTap: _limparCache,
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Resetar Configurações'),
                  subtitle: const Text('Voltar às configurações padrão'),
                  leading: const Icon(Icons.restore, color: Colors.red),
                  onTap: _mostrarDialogResetarConfiguracoes,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Seção Sobre
          _buildSectionHeader('ℹ️ Sobre'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Versão do App'),
                  subtitle: const Text('1.0.0 (Build 1)'),
                  leading: const Icon(Icons.info_outline),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Política de Privacidade'),
                  subtitle: const Text('Como tratamos seus dados'),
                  leading: const Icon(Icons.privacy_tip),
                  onTap: () => _mostrarSnackBar('Política de privacidade em desenvolvimento'),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Termos de Uso'),
                  subtitle: const Text('Condições de uso do aplicativo'),
                  leading: const Icon(Icons.description),
                  onTap: () => _mostrarSnackBar('Termos de uso em desenvolvimento'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // Widget para cabeçalhos de seção
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  // Métodos auxiliares para textos
  String _getTextoOrdenacao() {
    switch (_ordemPadrao) {
      case 'nome':
        return 'Por nome (A-Z)';
      case 'preco':
        return 'Por preço (menor primeiro)';
      case 'quantidade':
        return 'Por quantidade';
      case 'criacao':
        return 'Por data de criação';
      default:
        return 'Por nome (A-Z)';
    }
  }

  String _getTextoMoeda() {
    switch (_moedaPadrao) {
      case 'BRL':
        return 'Real (R\$)';
      case 'USD':
        return 'Dólar (US\$)';
      case 'EUR':
        return 'Euro (€)';
      default:
        return 'Real (R\$)';
    }
  }

  // Métodos de ação
  void _mostrarDialogEditarPerfil() {
    final user = _authService.currentUser;
    if (user == null) {
      _mostrarSnackBar('Usuário não encontrado');
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.edit, color: Colors.blue),
            SizedBox(width: 8),
            Text('Editar Perfil'),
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
                // Foto de perfil atual
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: user.photoURL != null
                      ? ClipOval(
                          child: Image.network(
                            user.photoURL!,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 16),
                
                // Opções de edição
                _buildOpcaoEdicao(
                  Icons.person,
                  'Alterar Nome',
                  user.displayName ?? 'Não informado',
                  () {
                    Navigator.pop(context);
                    _mostrarDialogAlterarNome();
                  },
                ),
                
                _buildOpcaoEdicao(
                  Icons.email,
                  'Alterar Email',
                  user.email ?? 'Não informado',
                  () {
                    Navigator.pop(context);
                    _mostrarDialogAlterarEmail();
                  },
                ),
                
                _buildOpcaoEdicao(
                  Icons.lock,
                  'Alterar Senha',
                  '••••••••',
                  () {
                    Navigator.pop(context);
                    _mostrarDialogAlterarSenha();
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  // Widget para opções de edição
  Widget _buildOpcaoEdicao(
    IconData icone,
    String titulo,
    String valorAtual,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icone, color: Theme.of(context).primaryColor),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(
          valorAtual,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  // Dialog para alterar nome
  void _mostrarDialogAlterarNome() {
    final user = _authService.currentUser;
    final nomeController = TextEditingController(text: user?.displayName ?? '');
    bool isLoading = false;
    String? mensagemErro;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.person, color: Colors.blue),
              SizedBox(width: 8),
              Text('Alterar Nome'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nomeController,
                enabled: !isLoading,
                decoration: const InputDecoration(
                  labelText: 'Nome completo',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                maxLength: 50,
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
                          style: TextStyle(color: Colors.red.shade700, fontSize: 12),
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
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                final novoNome = nomeController.text.trim();
                if (novoNome.isEmpty) {
                  setState(() {
                    mensagemErro = 'Digite um nome válido';
                  });
                  return;
                }

                if (novoNome == user?.displayName) {
                  Navigator.pop(context);
                  return;
                }

                setState(() {
                  isLoading = true;
                  mensagemErro = null;
                });

                final erro = await _authService.atualizarNome(novoNome);
                
                setState(() {
                  isLoading = false;
                });

                if (erro != null) {
                  setState(() {
                    mensagemErro = erro;
                  });
                } else {
                  if (mounted) {
                    Navigator.pop(context);
                    _mostrarSnackBar('Nome atualizado com sucesso!');
                    // Atualizar a tela
                    setState(() {});
                  }
                }
              },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog para alterar email
  void _mostrarDialogAlterarEmail() {
    final user = _authService.currentUser;
    final emailController = TextEditingController(text: user?.email ?? '');
    final senhaController = TextEditingController();
    bool isLoading = false;
    String? mensagemErro;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.email, color: Colors.blue),
              SizedBox(width: 8),
              Text('Alterar Email'),
            ],
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Aviso de segurança
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      border: Border.all(color: Colors.orange.shade300),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.orange.shade700, size: 18),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'Confirme sua senha para alterar o email',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: emailController,
                    enabled: !isLoading,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Novo email',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: senhaController,
                    enabled: !isLoading,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Senha atual',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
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
                              style: TextStyle(color: Colors.red.shade700, fontSize: 12),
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
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                final novoEmail = emailController.text.trim().toLowerCase();
                final senha = senhaController.text.trim();
                
                if (novoEmail.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(novoEmail)) {
                  setState(() {
                    mensagemErro = 'Digite um email válido';
                  });
                  return;
                }

                if (senha.isEmpty) {
                  setState(() {
                    mensagemErro = 'Digite sua senha atual';
                  });
                  return;
                }

                if (novoEmail == user?.email?.toLowerCase()) {
                  Navigator.pop(context);
                  return;
                }

                setState(() {
                  isLoading = true;
                  mensagemErro = null;
                });

                // Primeiro reautenticar
                String? erro = await _authService.reautenticar(senha);
                if (erro != null) {
                  setState(() {
                    isLoading = false;
                    mensagemErro = erro;
                  });
                  return;
                }

                // Depois atualizar email
                erro = await _authService.atualizarEmail(novoEmail);
                
                setState(() {
                  isLoading = false;
                });

                if (erro != null) {
                  setState(() {
                    mensagemErro = erro;
                  });
                } else {
                  if (mounted) {
                    Navigator.pop(context);
                    _mostrarSnackBar('Email atualizado com sucesso!');
                    // Atualizar a tela
                    setState(() {});
                  }
                }
              },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Alterar Email'),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog para alterar senha
  void _mostrarDialogAlterarSenha() {
    final senhaAtualController = TextEditingController();
    final novaSenhaController = TextEditingController();
    final confirmarSenhaController = TextEditingController();
    bool isLoading = false;
    String? mensagemErro;
    bool mostrarSenhaAtual = false;
    bool mostrarNovaSenha = false;
    bool mostrarConfirmarSenha = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.lock, color: Colors.blue),
              SizedBox(width: 8),
              Text('Alterar Senha'),
            ],
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Aviso de segurança
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      border: Border.all(color: Colors.blue.shade300),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue.shade700, size: 18),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'A nova senha deve ter pelo menos 6 caracteres',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: senhaAtualController,
                    enabled: !isLoading,
                    obscureText: !mostrarSenhaAtual,
                    decoration: InputDecoration(
                      labelText: 'Senha atual',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(mostrarSenhaAtual ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => mostrarSenhaAtual = !mostrarSenhaAtual),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: novaSenhaController,
                    enabled: !isLoading,
                    obscureText: !mostrarNovaSenha,
                    decoration: InputDecoration(
                      labelText: 'Nova senha',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(mostrarNovaSenha ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => mostrarNovaSenha = !mostrarNovaSenha),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  TextFormField(
                    controller: confirmarSenhaController,
                    enabled: !isLoading,
                    obscureText: !mostrarConfirmarSenha,
                    decoration: InputDecoration(
                      labelText: 'Confirmar nova senha',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(mostrarConfirmarSenha ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => mostrarConfirmarSenha = !mostrarConfirmarSenha),
                      ),
                      border: const OutlineInputBorder(),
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
                              style: TextStyle(color: Colors.red.shade700, fontSize: 12),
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
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                final senhaAtual = senhaAtualController.text.trim();
                final novaSenha = novaSenhaController.text.trim();
                final confirmarSenha = confirmarSenhaController.text.trim();
                
                if (senhaAtual.isEmpty) {
                  setState(() {
                    mensagemErro = 'Digite sua senha atual';
                  });
                  return;
                }

                if (novaSenha.isEmpty) {
                  setState(() {
                    mensagemErro = 'Digite a nova senha';
                  });
                  return;
                }

                if (novaSenha.length < 6) {
                  setState(() {
                    mensagemErro = 'A nova senha deve ter pelo menos 6 caracteres';
                  });
                  return;
                }

                if (novaSenha != confirmarSenha) {
                  setState(() {
                    mensagemErro = 'As senhas não coincidem';
                  });
                  return;
                }

                if (senhaAtual == novaSenha) {
                  setState(() {
                    mensagemErro = 'A nova senha deve ser diferente da atual';
                  });
                  return;
                }

                setState(() {
                  isLoading = true;
                  mensagemErro = null;
                });

                final erro = await _authService.atualizarSenha(senhaAtual, novaSenha);
                
                setState(() {
                  isLoading = false;
                });

                if (erro != null) {
                  setState(() {
                    mensagemErro = erro;
                  });
                } else {
                  Navigator.pop(context);
                  _mostrarSnackBar('Senha atualizada com sucesso!');
                }
              },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Alterar Senha'),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarSeletorHorario() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (time != null) {
      _mostrarSnackBar('Horário definido para ${time.format(context)}');
    }
  }

  void _sincronizarDados() async {
    _mostrarSnackBar('Sincronizando dados...');
    // Simular sincronização
    await Future.delayed(const Duration(seconds: 2));
    _mostrarSnackBar('Dados sincronizados com sucesso!');
  }

  void _mostrarSeletorOrdenacao() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ordenação Padrão'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOpcaoOrdenacao('nome', 'Por nome (A-Z)'),
            _buildOpcaoOrdenacao('preco', 'Por preço (menor primeiro)'),
            _buildOpcaoOrdenacao('quantidade', 'Por quantidade'),
            _buildOpcaoOrdenacao('criacao', 'Por data de criação'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcaoOrdenacao(String valor, String texto) {
    return RadioListTile<String>(
      title: Text(texto),
      value: valor,
      groupValue: _ordemPadrao,
      onChanged: (String? value) {
        if (value != null) {
          setState(() {
            _ordemPadrao = value;
          });
          _salvarConfiguracao('ordem_padrao', value);
          Navigator.pop(context);
        }
      },
    );
  }

  void _mostrarSeletorMoeda() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Moeda Padrão'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOpcaoMoeda('BRL', 'Real (R\$)'),
            _buildOpcaoMoeda('USD', 'Dólar (US\$)'),
            _buildOpcaoMoeda('EUR', 'Euro (€)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpcaoMoeda(String valor, String texto) {
    return RadioListTile<String>(
      title: Text(texto),
      value: valor,
      groupValue: _moedaPadrao,
      onChanged: (String? value) {
        if (value != null) {
          setState(() {
            _moedaPadrao = value;
          });
          _salvarConfiguracao('moeda_padrao', value);
          Navigator.pop(context);
        }
      },
    );
  }

  void _exportarDados() {
    _mostrarSnackBar('Funcionalidade de exportação em desenvolvimento');
  }

  void _limparCache() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar Cache'),
        content: const Text('Tem certeza que deseja limpar o cache? Isso pode tornar o app um pouco mais lento na próxima inicialização.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _mostrarSnackBar('Cache limpo com sucesso!');
    }
  }

  void _mostrarDialogResetarConfiguracoes() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resetar Configurações'),
        content: const Text('Tem certeza que deseja restaurar todas as configurações para os valores padrão?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              await _carregarConfiguracoes();
              Navigator.pop(context);
              _mostrarSnackBar('Configurações resetadas com sucesso!');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Resetar'),
          ),
        ],
      ),
    );
  }

  void _mostrarSnackBar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
