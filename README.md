
# mini-flix (projeto didático local)

Mini-Netflix local para aulas: catálogo + player HLS.

## Requisitos
- Node 18+
- FFmpeg instalado (ffmpeg -version)
- Git

## Passos

### 1) Instalar dependências
```bash
cd server
npm i
npx prisma generate
npx prisma migrate dev --name init
cd ../web
npm i
```

### 2) Converter um vídeo para HLS
Crie uma pasta para o filme:
```bash
mkdir -p ../server/media/movies/exemplo
```
Converta um arquivo `filme.mp4` para HLS multi-bitrate (opcional) ou simples:

**Simples:**
```bash
ffmpeg -i filme.mp4 -codec:V h264 -codec:a aac -start_number 0 -hls_time 6 -hls_list_size 0 -f hls ../server/media/movies/exemplo/master.m3u8
```

**Multi-bitrate (melhor para testes):**
```bash
ffmpeg -i filme.mp4   -filter:v:0 scale=-2:1080 -c:v:0 libx264 -b:v:0 5000k -preset veryfast   -filter:v:1 scale=-2:720  -c:v:1 libx264 -b:v:1 3000k -preset veryfast   -filter:v:2 scale=-2:480  -c:v:2 libx264 -b:v:2 1200k -preset veryfast   -map 0:v:0 -map 0:a:0 -c:a aac -ac 2 -b:a 128k   -f hls -hls_time 6 -hls_list_size 0 -master_pl_name master.m3u8   -var_stream_map "v:0,a:0 v:1,a:0 v:2,a:0"   -hls_segment_filename ../server/media/movies/exemplo/v%v/seg_%03d.ts   ../server/media/movies/exemplo/v%v/index.m3u8
```

### 3) Subir a API
```bash
cd server
cp .env.example .env   # edite se quiser
npm run dev
# API: http://localhost:3001
```

### 4) Registrar um título (seed)
```bash
curl -X POST http://localhost:3001/api/dev/seed
```
Isso cria um título apontando para `/media/movies/exemplo/master.m3u8`. Ajuste `hlsPath` conforme seu caminho.

### 5) Subir o Web
```bash
cd ../web
npm run dev
# Web: http://localhost:5173
```

Acesse o catálogo, clique no título e assista.

## Estrutura
- **server/** (Express + Prisma + SQLite). Serve `/media` e API `/api/titles`.
- **web/** (Vite + React + hls.js). Páginas: Home e Watch.

## Próximos passos (exercícios)
- Autenticação simples (JWT) e progresso de visualização.
- Página Admin para cadastrar títulos com formulário.
- “Continue Watching” na Home.
- Legendas (WebVTT) e troca de áudio.

> Use apenas vídeos com direitos livres (domínio público/OER). Projeto para fins educacionais.
