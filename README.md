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

## Como adicionar canais (ex.: TV Canção Nova)
Edite **`playlists/canais.m3u`** e acrescente 2 linhas por canal:
```
#EXTINF:-1 group-title="Religioso",TV Canção Nova
https://URL-OFICIAL-DO-STREAM.m3u8
```
- `group-title` = categoria que aparece no app; o texto depois da vírgula = nome do canal.
- A URL deve ser um `.m3u8` público/oficial divulgado pela emissora (site, app ou suporte).
- Salvou o arquivo? Não precisa reiniciar: a pasta é montada no container e o player só precisa recarregar a playlist.
- Valide o link antes: `./scripts/teste_iptv.sh "URL" 15`

## Como usar (passo a passo)
1. `docker compose up -d` e confirme com `docker compose ps`.
2. Abra no navegador `http://SEU_IP:8080/stat` (deve mostrar o canal1 ativo).
3. No VLC: *Mídia > Abrir Fluxo de Rede* e cole `http://SEU_IP:8080/playlists/canais.m3u`.
4. No TiviMate / IPTV Smarters: adicionar playlist por **URL M3U** com o mesmo endereço.
5. Logs: `docker compose logs -f`. Parar: `docker compose down`.
6. Para o celular/TV acessarem, ficar na mesma rede Wi-Fi do PC, liberar as portas 8080 e 1935 no firewall.

## Aviso
O conteúdo das playlists é de responsabilidade de quem publica o repositório. Não inclua streams sem autorização de transmissão nem credenciais de terceiros.
