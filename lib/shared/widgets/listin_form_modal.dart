import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_utils.dart';
import '../../firestore/models/listin.dart';

/// Modal para criação e edição de listins
class ListinFormModal extends StatefulWidget {
  final Listin? listin;
  final Function(Listin) onSave;
  
  const ListinFormModal({
    super.key,
    this.listin,
    required this.onSave,
  });

  @override
  State<ListinFormModal> createState() => _ListinFormModalState();
}

class _ListinFormModalState extends State<ListinFormModal> {
  late final TextEditingController _nameController;
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.listin?.name ?? '');
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.listin != null;
    final title = isEditing 
        ? '${AppStrings.editListin} ${widget.listin!.name}'
        : AppStrings.addListin;
    
    return Container(
      height: MediaQuery.of(context).size.height,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: ListView(
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppDimensions.paddingMedium),
          TextFormField(
            controller: _nameController,
            enabled: !_isLoading,
            decoration: const InputDecoration(
              label: Text(AppStrings.listinNameLabel),
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.list_alt),
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleSave(),
          ),
          const SizedBox(height: AppDimensions.paddingMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _isLoading ? null : () => NavigationUtils.goBack(context),
                child: const Text(AppStrings.cancel),
              ),
              const SizedBox(width: AppDimensions.paddingMedium),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSave,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  void _handleSave() {
    final name = _nameController.text.trim();
    
    if (!ValidationUtils.isNotEmpty(name)) {
      SnackBarUtils.showError(context, 'Por favor, digite um nome para a lista');
      return;
    }
    
    setState(() {
      _isLoading = true;
    });
    
    final listin = Listin(
      id: widget.listin?.id ?? const Uuid().v1(),
      name: name,
    );
    
    try {
      widget.onSave(listin);
      NavigationUtils.goBack(context);
    } catch (e) {
      SnackBarUtils.showError(context, 'Erro ao salvar a lista: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

/// Utilitários para mostrar o modal de formulário de listin
class ListinFormModalUtils {
  static void show(
    BuildContext context,
    Function(Listin) onSave, {
    Listin? listin,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.borderRadiusLarge),
        ),
      ),
      builder: (context) => ListinFormModal(
        listin: listin,
        onSave: onSave,
      ),
    );
  }
}
