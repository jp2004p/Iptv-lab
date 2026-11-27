#!/usr/bin/env bash
# Testa todas as URLs de uma playlist M3U e gera um CSV.
# Uso: ./scripts/teste_playlist.sh playlists/canais.m3u
M3U="$1"; [ -z "$M3U" ] && { echo "Uso: $0 arquivo.m3u"; exit 1; }
OUT="resultado_$(date +%Y%m%d_%H%M%S).csv"
echo "canal,url,http,tempo_conexao_s,resolucao,codec_video" > "$OUT"
NOME=""
while IFS= read -r linha; do
  case "$linha" in
    "#EXTINF"*) NOME="${linha##*,}" ;;
    http*|rtmp*)
      HTTP=$(curl -s -o /dev/null -m 10 -w "%{http_code},%{time_connect}" "$linha" 2>/dev/null || echo "000,0")
      INFO=$(ffprobe -v error -timeout 10000000 -select_streams v:0 \
        -show_entries stream=codec_name,width,height -of csv=p=0 "$linha" 2>/dev/null | head -n1)
      CODEC="${INFO%%,*}"; RES=$(echo "$INFO" | awk -F, '{print $2"x"$3}')
      echo "\"$NOME\",\"$linha\",$HTTP,$RES,$CODEC" >> "$OUT"
      echo "$NOME -> HTTP ${HTTP%%,*} ${RES:-sem video}"
      ;;
  esac
done < "$M3U"
echo "Salvo em $OUT"
