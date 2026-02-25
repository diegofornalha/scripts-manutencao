#!/bin/bash

echo "=========================================="
echo "  LIMPEZA SEGURA DE CPU"
echo "=========================================="
echo ""

# 1. Verificar CPU ANTES
echo "=== CPU ANTES DA LIMPEZA ==="
ps aux --sort=-%cpu | head -n 10
echo ""

# 2. Matar Next.js Build (seguro)
echo "=== MATANDO PROCESSO: Next.js Build ==="
if ps aux | grep -q "[n]ext build"; then
    sudo pkill -9 -f "next build"
    echo "✅ Processo Next.js Build finalizado"
else
    echo "✅ Nenhum processo Next.js Build encontrado"
fi
echo ""

# 3. Verificar processos zumbis
echo "=== LIMPANDO PROCESSOS ZUMBIS ==="
ZOMBIES=$(ps aux | grep -c defunct)
echo "Processos zumbis encontrados: $ZOMBIES"
if [ $ZOMBIES -gt 0 ]; then
    # Zombies são limpos automaticamente, mas podemos tentar
    sudo kill -9 $(ps aux | grep defunct | awk '{print $2}') 2>/dev/null || echo "Zombies serão limpos automaticamente"
fi
echo ""

# 4. Limpar cache se necessário
echo "=== VERIFICANDO MEMÓRIA CACHE ==="
free -h
echo ""

# 5. Esperar 3 segundos
echo "Aguardando 3 segundos..."
sleep 3
echo ""

# 6. Verificar CPU DEPOIS
echo "=== CPU DEPOIS DA LIMPEZA ==="
ps aux --sort=-%cpu | head -n 10
echo ""

# 7. Load Average
echo "=== LOAD AVERAGE ==="
uptime
echo ""

echo "=========================================="
echo "  LIMPEZA CONCLUÍDA"
echo "=========================================="
