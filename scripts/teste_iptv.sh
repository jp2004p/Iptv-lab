#!/usr/bin/env bash
# Teste de stream IPTV - trabalho de faculdade
# Uso: ./teste_iptv.sh "URL_DO_STREAM" [duração_em_segundos]
# Requisitos: curl, ffmpeg (inclui ffprobe)

URL="$1"
DUR="${2:-15}"

if [ -z "$URL" ]; then
  echo "Uso: $0 \"URL_DO_STREAM\" [duração_em_segundos]"
  exit 1
fi

for cmd in curl ffprobe ffmpeg; do
  command -v "$cmd" >/dev/null || { echo "Instale o '$cmd' primeiro."; exit 1; }
done

RELATORIO="relatorio_$(date +%Y%m%d_%H%M%S).txt"

{
echo "=== RELATÓRIO DE TESTE IPTV ==="
echo "Data:     $(date)"
echo "Duração:  ${DUR}s"
echo

echo "--- 1. Resposta HTTP do servidor ---"
curl -sS -I -m 10 -o /dev/null \
  -w "Código HTTP:        %{http_code}\nTempo de conexão:   %{time_connect}s\nTempo até 1º byte:  %{time_starttransfer}s\n" \
  "$URL" || echo "FALHA: servidor não respondeu"
echo

echo "--- 2. Análise do stream (codecs e resolução) ---"
ffprobe -v error -timeout 10000000 \
  -show_entries stream=codec_type,codec_name,width,height,avg_frame_rate,bit_rate \
  -of default=noprint_wrappers=1 "$URL" || echo "FALHA: não foi possível analisar o stream"
echo

echo "--- 3. Estabilidade (leitura contínua por ${DUR}s) ---"
INICIO=$(date +%s)
ffmpeg -hide_banner -loglevel warning -stats -t "$DUR" -i "$URL" -f null - 2>&1 | tail -n 5
STATUS=${PIPESTATUS[0]}
FIM=$(date +%s)
echo "Tempo real decorrido: $((FIM - INICIO))s"
if [ "$STATUS" -eq 0 ]; then
  echo "RESULTADO: stream estável durante o teste"
else
  echo "RESULTADO: stream falhou ou caiu durante o teste"
fi
} 2>&1 | tee "$RELATORIO"

echo
echo "Relatório salvo em: $RELATORIO"
