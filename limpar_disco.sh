#!/bin/bash

echo "=========================================="
echo "  LIMPEZA DE DISCO - OPÇÕES SEGURAS"
echo "  $(date)"
echo "=========================================="
echo ""

# Função para confirmar ação
confirm() {
    read -p "$1 (s/n): " response
    case "$response" in
        [sS][iI][mM]|[sS]) return 0 ;;
        *) return 1 ;;
    esac
}

echo "Disco atual: $(df -h / | awk 'NR==2 {print $3 "/" $2 " usado (" $5 ")"}')"
echo ""

TOTAL_LIBERADO=0

# 1. Limpar cache NPM
echo "=== 1. CACHE NPM ==="
NPM_CACHE_SIZE=$(du -sh ~/.npm 2>/dev/null | awk '{print $1}')
echo "Tamanho do cache NPM: $NPM_CACHE_SIZE"
if confirm "Limpar cache NPM?"; then
    npm cache clean --force
    echo "✅ Cache NPM limpo"
else
    echo "❌ Pulado"
fi
echo ""

# 2. Limpar cache Yarn
echo "=== 2. CACHE YARN ==="
YARN_CACHE_SIZE=$(du -sh ~/.yarn 2>/dev/null | awk '{print $1}')
echo "Tamanho do cache Yarn: $YARN_CACHE_SIZE"
if [ -d ~/.yarn ]; then
    if confirm "Limpar cache Yarn?"; then
        yarn cache clean --all 2>/dev/null || echo "Yarn não disponível"
        echo "✅ Cache Yarn limpo"
    else
        echo "❌ Pulado"
    fi
fi
echo ""

# 3. Limpar builds temporários
echo "=== 3. ARQUIVOS DE BUILD TEMPORÁRIOS ==="
echo "Diretórios .next encontrados:"
find /home/agents -type d -name ".next" -exec du -sh {} \; 2>/dev/null
echo ""
if confirm "Remover diretórios .next (builds Next.js)?"; then
    find /home/agents -type d -name ".next" -exec rm -rf {} + 2>/dev/null
    echo "✅ Diretórios .next removidos"
else
    echo "❌ Pulado"
fi
echo ""

# 4. Limpar node_modules de projetos não essenciais
echo "=== 4. NODE_MODULES DUPLICADOS ==="
echo "Cursor Server node_modules:"
du -sh ~/.cursor-server/bin/*/node_modules 2>/dev/null | head -n 5
echo ""
if confirm "Remover node_modules antigos do Cursor Server?"; then
    # Mantém apenas a versão mais recente
    CURRENT_VERSION=$(ls -t ~/.cursor-server/bin/ | head -n 1)
    find ~/.cursor-server/bin -maxdepth 1 -type d ! -name "$CURRENT_VERSION" ! -name "bin" -exec rm -rf {}/node_modules \; 2>/dev/null
    echo "✅ Versões antigas do Cursor Server limpas"
else
    echo "❌ Pulado"
fi
echo ""

# 5. Limpar cache npx
echo "=== 5. CACHE NPX ==="
NPX_CACHE_SIZE=$(du -sh ~/.npm/_npx 2>/dev/null | awk '{print $1}')
echo "Tamanho do cache npx: $NPX_CACHE_SIZE"
if [ -d ~/.npm/_npx ]; then
    if confirm "Limpar cache npx?"; then
        rm -rf ~/.npm/_npx
        echo "✅ Cache npx limpo"
    else
        echo "❌ Pulado"
    fi
fi
echo ""

# 6. Limpar logs antigos
echo "=== 6. LOGS DO SISTEMA ==="
echo "Tamanho de /var/log:"
sudo du -sh /var/log 2>/dev/null
echo ""
if confirm "Limpar logs antigos (>7 dias)?"; then
    sudo find /var/log -type f -name "*.log" -mtime +7 -delete 2>/dev/null
    sudo find /var/log -type f -name "*.gz" -delete 2>/dev/null
    echo "✅ Logs antigos removidos"
else
    echo "❌ Pulado"
fi
echo ""

# 7. Limpar journal do systemd
echo "=== 7. JOURNAL LOGS ==="
sudo journalctl --disk-usage 2>/dev/null
echo ""
if confirm "Limpar journal logs (manter apenas 3 dias)?"; then
    sudo journalctl --vacuum-time=3d
    echo "✅ Journal logs limpos"
else
    echo "❌ Pulado"
fi
echo ""

# 8. Limpar arquivos temporários
echo "=== 8. ARQUIVOS TEMPORÁRIOS ==="
TMP_SIZE=$(du -sh /tmp 2>/dev/null | awk '{print $1}')
echo "Tamanho de /tmp: $TMP_SIZE"
if confirm "Limpar arquivos temporários em /tmp (>7 dias)?"; then
    sudo find /tmp -type f -mtime +7 -delete 2>/dev/null
    echo "✅ Arquivos temporários antigos removidos"
else
    echo "❌ Pulado"
fi
echo ""

# 9. Limpar APT cache
echo "=== 9. CACHE APT ==="
APT_CACHE_SIZE=$(du -sh /var/cache/apt 2>/dev/null | awk '{print $1}')
echo "Tamanho do cache APT: $APT_CACHE_SIZE"
if confirm "Limpar cache APT?"; then
    sudo apt-get clean
    sudo apt-get autoclean
    sudo apt-get autoremove -y
    echo "✅ Cache APT limpo"
else
    echo "❌ Pulado"
fi
echo ""

# 10. Limpar Sentry MCP node_modules
echo "=== 10. SENTRY MCP NODE_MODULES ==="
SENTRY_SIZE=$(du -sh ~/.claude/sentry-mcp/node_modules 2>/dev/null | awk '{print $1}')
echo "Tamanho: $SENTRY_SIZE"
if [ -d ~/.claude/sentry-mcp/node_modules ]; then
    if confirm "Remover node_modules do Sentry MCP (pode reinstalar depois)?"; then
        rm -rf ~/.claude/sentry-mcp/node_modules
        echo "✅ Sentry MCP node_modules removido"
    else
        echo "❌ Pulado"
    fi
fi
echo ""

# Resultado final
echo "=========================================="
echo "  LIMPEZA CONCLUÍDA"
echo "=========================================="
echo ""
echo "Espaço em disco APÓS limpeza:"
df -h / | awk 'NR==2 {print $3 "/" $2 " usado (" $5 ")"}'
echo ""
echo "Espaço disponível:"
df -h / | awk 'NR==2 {print $4 " livres"}'
echo ""
