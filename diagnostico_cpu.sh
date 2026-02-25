#!/bin/bash

echo "=========================================="
echo "  DIAGNÓSTICO DE USO DE CPU - $(date)"
echo "=========================================="
echo ""

echo "=== 1. LOAD AVERAGE E UPTIME ==="
uptime
echo ""

echo "=== 2. INFORMAÇÕES DE CPU ==="
lscpu | grep -E "^CPU\(s\)|Model name|Thread|Core"
echo ""

echo "=== 3. TOP 15 PROCESSOS POR USO DE CPU ==="
ps aux --sort=-%cpu | head -n 16
echo ""

echo "=== 4. TOP 15 PROCESSOS POR USO DE MEMÓRIA ==="
ps aux --sort=-%mem | head -n 16
echo ""

echo "=== 5. PROCESSOS NODE.JS ==="
ps aux | grep -E "[n]ode" | head -n 10
echo ""

echo "=== 6. PROCESSOS RUBY/RAILS (A2a) ==="
ps aux | grep -E "[r]uby|[p]uma|[s]idekiq" | head -n 10
echo ""

echo "=== 7. PROCESSOS POSTGRESQL ==="
ps aux | grep -E "[p]ostgres" | head -n 10
echo ""

echo "=== 8. PROCESSOS REDIS ==="
ps aux | grep -E "[r]edis" | head -n 5
echo ""

echo "=== 9. USO DE MEMÓRIA ==="
free -h
echo ""

echo "=== 10. USO DE DISCO ==="
df -h | grep -E "Filesystem|/dev/"
echo ""

echo "=== 11. TOTAL DE PROCESSOS RODANDO ==="
ps aux | wc -l
echo ""

echo "=== 12. PROCESSOS ZUMBIS ==="
ps aux | grep -E "defunct|<defunct>" | wc -l
echo ""

echo "=== 13. CONEXÕES DE REDE ATIVAS ==="
ss -s 2>/dev/null || netstat -s 2>/dev/null | head -n 5
echo ""

echo "=== 14. PROCESSOS DOCKER (se houver) ==="
docker ps 2>/dev/null | head -n 10 || echo "Docker não disponível ou sem processos"
echo ""

echo "=== 15. PODS KUBERNETES (se houver) ==="
kubectl get pods --all-namespaces 2>/dev/null | head -n 20 || echo "Kubernetes não disponível"
echo ""

echo "=========================================="
echo "  DIAGNÓSTICO CONCLUÍDO"
echo "=========================================="
