# IPTV Lab

Servidor IPTV de laboratório com **nginx-rtmp + FFmpeg** em Docker. Recebe um stream via RTMP, converte para **HLS** e publica uma playlist M3U acessível por URL. Projeto acadêmico.

## Requisitos
Docker e Docker Compose.

## Subir o servidor
```bash
docker compose up -d
```
Isso inicia o servidor RTMP/HLS e um canal de teste (`canal1`) gerado pelo FFmpeg.

## URLs
| Recurso | URL |
|---|---|
| Stream HLS | `http://SEU_IP:8080/hls/canal1.m3u8` |
| Playlist | `http://SEU_IP:8080/playlists/canais.m3u` |
| Estatísticas RTMP | `http://SEU_IP:8080/stat` |

Troque `SEU_IP` pelo IP da máquina (`ip a` / `ipconfig`) e edite `playlists/canais.m3u`.
Use a URL da playlist em VLC, TiviMate, IPTV Smarters etc.

## Transmitir um vídeo seu em loop
Coloque `video.mp4` em `media/` e troque o `command` do serviço `canal1` por:
```
-re -stream_loop -1 -i /media/video.mp4 -c:v libx264 -preset veryfast -g 50 -c:a aac -f flv rtmp://rtmp/live/canal1
```
Use apenas conteúdo do qual você tenha os direitos.

## Testar
```bash
./scripts/teste_iptv.sh "http://SEU_IP:8080/hls/canal1.m3u8" 15
./scripts/teste_playlist.sh playlists/canais.m3u
```

## Aviso
O conteúdo das playlists é de responsabilidade de quem publica o repositório. Não inclua streams sem autorização de transmissão nem credenciais de terceiros.
