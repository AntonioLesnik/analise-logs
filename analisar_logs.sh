
DATA=$(date -d "yesterday" +%Y-%m-%d)
LOGFILE="/var/log/webserver/access_${DATA}.log"
RELATORIO="/relatorios/log_${DATA}.txt"

mkdir -p /relatorios

if [ ! -f "$LOGFILE" ]; then
    echo "Erro: Log de $DATA não encontrado!"
    exit 1
fi

total_req=$(wc -l < "$LOGFILE")
erros_404=$(grep "404" "$LOGFILE" | wc -l)
erros_500=$(grep "500" "$LOGFILE" | wc -l)

echo "RELATÓRIO DE LOGS - $DATA" > "$RELATORIO"
echo "=========================================" >> "$RELATORIO"
echo "Total de requisições: $total_req" >> "$RELATORIO"
echo "Erros 404: $erros_404" >> "$RELATORIO"
echo "Erros 500: $erros_500" >> "$RELATORIO"
echo "" >> "$RELATORIO"

echo "Páginas com mais erros 404:" >> "$RELATORIO"
grep "404" "$LOGFILE" | awk -F'|' '{print $3}' | sort | uniq -c | sort -nr | head -5 >> "$RELATORIO"

echo "" >> "$RELATORIO"
echo "Requisições lentas (> 2s):" >> "$RELATORIO"
awk -F'|' '$4 > 2' "$LOGFILE" >> "$RELATORIO"

if [ "$erros_500" -gt 10 ]; then
    echo "ALERTA: Mais de 10 erros 500 detectados!" 
fi

echo "Relatório gerado em $RELATORIO"
