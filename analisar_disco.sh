#!/bin/bash

echo "=========================================="
echo "  ANÁLISE DE ESPAÇO EM DISCO"
echo "  $(date)"
echo "=========================================="
echo ""

# 1. Uso geral do disco
echo "=== 1. USO GERAL DO DISCO ==="
df -h | grep -E "Filesystem|/dev/"
echo ""

# 2. Diretórios que mais ocupam espaço (top 20)
echo "=== 2. TOP 20 DIRETÓRIOS MAIORES (pode demorar um pouco...) ==="
du -h --max-depth=2 / 2>/dev/null | sort -hr | head -n 20
echo ""

# 3. Logs do sistema
echo "=== 3. LOGS DO SISTEMA ==="
echo "Tamanho total de /var/log:"
du -sh /var/log 2>/dev/null
echo ""
echo "Maiores arquivos de log:"
find /var/log -type f -name "*.log" -exec du -h {} \; 2>/dev/null | sort -hr | head -n 10
echo ""

# 4. Docker
echo "=== 4. DOCKER ==="
echo "Espaço usado pelo Docker:"
docker system df 2>/dev/null || echo "Docker não disponível"
echo ""

# 5. Imagens Docker
echo "=== 5. IMAGENS DOCKER ==="
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}" 2>/dev/null | head -n 20 || echo "Docker não disponível"
echo ""

# 6. Volumes Docker
echo "=== 6. VOLUMES DOCKER ==="
docker volume ls -q 2>/dev/null | wc -l | awk '{print "Total de volumes: " $1}'
echo ""

# 7. Containers parados
echo "=== 7. CONTAINERS DOCKER PARADOS ==="
docker ps -a --filter "status=exited" --format "table {{.Names}}\t{{.Status}}\t{{.Size}}" 2>/dev/null || echo "Nenhum container parado"
echo ""

# 8. Package managers cache
echo "=== 8. CACHE DE GERENCIADORES DE PACOTES ==="
echo "APT cache:"
du -sh /var/cache/apt 2>/dev/null || echo "N/A"
echo ""
echo "NPM cache:"
du -sh ~/.npm 2>/dev/null || echo "N/A"
du -sh /root/.npm 2>/dev/null || echo "N/A"
echo ""
echo "Yarn cache:"
du -sh ~/.yarn 2>/dev/null || echo "N/A"
du -sh /root/.yarn 2>/dev/null || echo "N/A"
echo ""
echo "Pip cache:"
du -sh ~/.cache/pip 2>/dev/null || echo "N/A"
du -sh /root/.cache/pip 2>/dev/null || echo "N/A"
echo ""

# 9. Node_modules
echo "=== 9. DIRETÓRIOS NODE_MODULES ==="
find /home/agents -type d -name "node_modules" -exec du -sh {} \; 2>/dev/null | sort -hr
echo ""

# 10. Builds e dist
echo "=== 10. DIRETÓRIOS DE BUILD ==="
echo "Diretórios 'dist':"
find /home/agents -type d -name "dist" -exec du -sh {} \; 2>/dev/null | sort -hr | head -n 10
echo ""
echo "Diretórios 'build':"
find /home/agents -type d -name "build" -exec du -sh {} \; 2>/dev/null | sort -hr | head -n 10
echo ""
echo "Diretórios '.next':"
find /home/agents -type d -name ".next" -exec du -sh {} \; 2>/dev/null | sort -hr | head -n 10
echo ""

# 11. Arquivos temporários
echo "=== 11. ARQUIVOS TEMPORÁRIOS ==="
echo "Tamanho de /tmp:"
du -sh /tmp 2>/dev/null
echo ""
echo "Maiores arquivos em /tmp:"
find /tmp -type f -exec du -h {} \; 2>/dev/null | sort -hr | head -n 10
echo ""

# 12. Journal logs (systemd)
echo "=== 12. JOURNAL LOGS (SYSTEMD) ==="
journalctl --disk-usage 2>/dev/null || echo "N/A"
echo ""

# 13. Kubernetes
echo "=== 13. KUBERNETES ==="
echo "Logs de pods (se disponível):"
du -sh /var/log/pods 2>/dev/null || echo "N/A"
echo ""

# 14. PostgreSQL
echo "=== 14. POSTGRESQL ==="
du -sh /var/lib/postgresql 2>/dev/null || echo "N/A"
echo ""

# 15. Redis
echo "=== 15. REDIS ==="
du -sh /var/lib/redis 2>/dev/null || echo "N/A"
echo ""

# 16. Arquivos grandes (>100MB)
echo "=== 16. ARQUIVOS MAIORES QUE 100MB ==="
echo "Procurando arquivos grandes (pode demorar)..."
find /home/agents -type f -size +100M -exec du -h {} \; 2>/dev/null | sort -hr | head -n 10
echo ""

# 17. Git repositories
echo "=== 17. DIRETÓRIOS .GIT ==="
find /home/agents -type d -name ".git" -exec du -sh {} \; 2>/dev/null | sort -hr | head -n 10
echo ""

echo "=========================================="
echo "  ANÁLISE CONCLUÍDA"
echo "=========================================="
