#!/bin/bash
# Script para sincronizar com GitHub

echo "🔄 Sincronizando com GitHub..."

# Adicionar todas as alterações
git add .

# Verificar se há mudanças
if [ -n "$(git status --porcelain)" ]; then
    # Pedir descrição das alterações
    echo "Digite uma descrição das alterações:"
    read -r message
    
    # Commit
    git commit -m "$message"
    
    # Push
    git push
    
    echo "✅ Sincronização concluída!"
else
    echo "ℹ️  Nenhuma alteração para sincronizar."
fi
