# 🎬 Mini-Flix

[![Node.js Version](https://img.shields.io/badge/node-%3E%3D18.0.0-brightgreen)](https://nodejs.org/)
[![React](https://img.shields.io/badge/react-18.3.1-blue)](https://reactjs.org/)
[![Express](https://img.shields.io/badge/express-4.19.2-lightgrey)](https://expressjs.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

> **Clone educacional da Netflix** construído com React, Express e streaming HLS para fins didáticos.

Mini-Netflix local completo com catálogo de filmes, player de vídeo adaptativo (HLS) e interface moderna inspirada na Netflix. Ideal para aprender sobre streaming de vídeo, arquitetura fullstack e desenvolvimento web moderno.

## 📋 Índice

- [Características](#-características)
- [Demo](#-demo)
- [Tecnologias](#-tecnologias)
- [Pré-requisitos](#-pré-requisitos)
- [Instalação Rápida](#-instalação-rápida)
- [Estrutura do Projeto](#-estrutura-do-projeto)
- [Como Funciona](#-como-funciona)
- [Documentação](#-documentação)
- [Conversão de Vídeos](#-conversão-de-vídeos)
- [Próximos Passos](#-próximos-passos)
- [Licença](#-licença)

## ✨ Características

- 🎥 **Player HLS**: Streaming adaptativo de vídeo com múltiplas qualidades
- 🎨 **Interface Netflix**: Design moderno e responsivo inspirado na Netflix
- 📱 **Responsivo**: Funciona perfeitamente em desktop, tablet e mobile
- 🔍 **Catálogo Dinâmico**: Sistema de linhas de filmes com scroll horizontal
- 🎬 **Banner Destaque**: Título em destaque na home com play direto
- 📊 **API RESTful**: Backend completo com Express e Prisma
- 💾 **Banco SQLite**: Banco de dados leve e portátil
- ⚡ **Vite**: Build super rápido e hot module replacement
- 🎯 **TypeScript Ready**: Estrutura preparada para migração TypeScript

## 🎥 Demo

### Tela Home
- Banner com título em destaque
- Linhas de filmes: "Adicionados Recentemente", "Populares", "Catálogo Completo"
- Cards de filmes com hover effects
- Navegação com setas esquerda/direita

### Tela Watch
- Player de vídeo HLS com controles nativos
- Informações do título (nome, descrição, duração)
- Botões de ação (lista, like, share)
- Recomendações de títulos similares

## 🛠 Tecnologias

### Frontend
- **React 18.3** - Biblioteca UI
- **React Router 6** - Roteamento SPA
- **Vite 5** - Build tool e dev server
- **hls.js** - Player HLS para navegadores
- **Axios** - Cliente HTTP

### Backend
- **Express 4** - Framework web Node.js
- **Prisma 5** - ORM moderno para Node.js
- **SQLite** - Banco de dados relacional
- **CORS** - Middleware para Cross-Origin Resource Sharing

### Streaming
- **HLS (HTTP Live Streaming)** - Protocolo de streaming adaptativo
- **FFmpeg** - Ferramenta para conversão de vídeo

## 📦 Pré-requisitos

Antes de começar, certifique-se de ter instalado:

- **Node.js 18+** - [Download](https://nodejs.org/)
- **FFmpeg** - [Download](https://ffmpeg.org/download.html)
- **Git** - [Download](https://git-scm.com/)

Verificar instalação:
```bash
node --version   # v18.0.0 ou superior
npm --version    # 9.0.0 ou superior
ffmpeg -version  # FFmpeg version 4.0 ou superior
```

## 🚀 Instalação Rápida

### Opção 1: Script Automático (Windows)

```powershell
# Clone o repositório
git clone https://github.com/duwalace/mini-netflix.git
cd mini-netflix

# Execute o script de inicialização
.\iniciar-projeto.ps1
```

O script faz tudo automaticamente:
- Instala dependências
- Cria o banco de dados
- Popula dados de exemplo
- Inicia backend e frontend

### Opção 2: Instalação Manual

```bash
# 1. Clone o repositório
git clone https://github.com/duwalace/mini-netflix.git
cd mini-netflix

# 2. Instalar dependências do backend
cd server
npm install
npx prisma generate
npx prisma migrate dev --name init

# 3. Instalar dependências do frontend
cd ../web
npm install

# 4. Iniciar o backend (terminal 1)
cd ../server
cp .env.example .env
npm run dev
# API rodando em: http://localhost:3001

# 5. Popular o banco com dados (terminal 2)
curl -X POST http://localhost:3001/api/dev/seed
# ou PowerShell: Invoke-WebRequest -Uri "http://localhost:3001/api/dev/seed" -Method POST

# 6. Iniciar o frontend (terminal 3)
cd web
npm run dev
# Web rodando em: http://localhost:5174
```

Acesse: **http://localhost:5174**

## 📁 Estrutura do Projeto

```
mini-flix/
├── server/                  # Backend (API)
│   ├── src/
│   │   └── index.js        # Servidor Express e rotas
│   ├── prisma/
│   │   ├── schema.prisma   # Schema do banco de dados
│   │   └── migrations/     # Migrações do banco
│   ├── media/              # Arquivos estáticos (vídeos HLS)
│   │   ├── movies/         # Vídeos dos filmes
│   │   └── capas/          # Imagens de capa
│   ├── package.json
│   └── .env.example
│
├── web/                     # Frontend (React)
│   ├── src/
│   │   ├── components/     # Componentes React
│   │   │   ├── Banner.jsx
│   │   │   ├── MovieCard.jsx
│   │   │   ├── MovieRow.jsx
│   │   │   ├── Navbar.jsx
│   │   │   └── VideoPlayer.jsx
│   │   ├── pages/          # Páginas
│   │   │   ├── Home.jsx    # Catálogo
│   │   │   └── Watch.jsx   # Player
│   │   ├── App.jsx         # Componente raiz
│   │   └── main.jsx        # Entry point
│   ├── index.html
│   ├── vite.config.js
│   └── package.json
│
├── COMO_FUNCIONA.md        # Documentação detalhada
├── GUIA_RAPIDO.md          # Guia de início rápido
├── iniciar-projeto.ps1     # Script de inicialização
├── verificar-status.ps1    # Script de verificação
└── README.md               # Este arquivo
```

## 🔄 Como Funciona

### Arquitetura

```
┌─────────────┐         ┌─────────────┐         ┌──────────────┐
│   FRONTEND  │ ──────► │   BACKEND   │ ──────► │   BANCO DE   │
│  (React)    │  HTTP   │  (Express)  │  Prisma │   DADOS      │
│ Port 5174   │  API    │  Port 3001  │         │  (SQLite)    │
└─────────────┘         └─────────────┘         └──────────────┘
```

### Fluxo de Dados

1. **Usuário acessa Home**: Frontend faz `GET /api/titles`
2. **Backend busca títulos**: Prisma consulta SQLite
3. **Dados retornados**: JSON com lista de filmes
4. **Frontend renderiza**: Banner + MovieRows com cards
5. **Usuário clica em filme**: Navega para `/watch/:id`
6. **Player carrega**: Faz `GET /api/titles/:id` e monta URL do HLS
7. **Streaming HLS**: hls.js baixa e reproduz segmentos de vídeo

### Endpoints da API

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| `GET` | `/api/titles` | Lista todos os títulos |
| `GET` | `/api/titles/:id` | Busca título específico |
| `POST` | `/api/dev/seed` | Cria título de exemplo |
| `GET` | `/media/*` | Serve arquivos estáticos (vídeos, imagens) |

## 📚 Documentação

O projeto inclui documentação completa:

- **[COMO_FUNCIONA.md](./COMO_FUNCIONA.md)** - Explicação detalhada da arquitetura, componentes e fluxos
- **[GUIA_RAPIDO.md](./GUIA_RAPIDO.md)** - Guia de início rápido e FAQ
- **[SOLUCAO.txt](./SOLUCAO.txt)** - Troubleshooting e soluções de problemas

### Scripts Úteis

```powershell
# Verificar status completo do projeto
.\verificar-status.ps1

# Iniciar tudo automaticamente
.\iniciar-projeto.ps1
```

## 🎞 Conversão de Vídeos

Para adicionar seus próprios vídeos, você precisa convertê-los para HLS usando FFmpeg.

### Converter para HLS (Simples)

```bash
# Criar pasta do filme
mkdir -p server/media/movies/meu-filme

# Converter vídeo
ffmpeg -i video.mp4 \
  -codec:v h264 \
  -codec:a aac \
  -start_number 0 \
  -hls_time 6 \
  -hls_list_size 0 \
  -f hls \
  server/media/movies/meu-filme/master.m3u8
```

### Converter para HLS (Multi-bitrate)

Para melhor experiência com adaptive bitrate:

```bash
ffmpeg -i video.mp4 \
  -filter:v:0 "scale=-2:1080" -c:v:0 libx264 -b:v:0 5000k -preset veryfast \
  -filter:v:1 "scale=-2:720"  -c:v:1 libx264 -b:v:1 3000k -preset veryfast \
  -filter:v:2 "scale=-2:480"  -c:v:2 libx264 -b:v:2 1200k -preset veryfast \
  -map 0:v:0 -map 0:a:0 -c:a aac -ac 2 -b:a 128k \
  -f hls -hls_time 6 -hls_list_size 0 \
  -master_pl_name master.m3u8 \
  -var_stream_map "v:0,a:0 v:1,a:0 v:2,a:0" \
  -hls_segment_filename "server/media/movies/meu-filme/v%v/seg_%03d.ts" \
  server/media/movies/meu-filme/v%v/index.m3u8
```

### Adicionar ao Banco

```sql
-- Conectar ao banco
sqlite3 server/prisma/dev.db

-- Inserir novo título
INSERT INTO Title (name, description, coverUrl, hlsPath, duration)
VALUES (
  'Meu Filme',
  'Descrição do filme',
  '/media/capas/meu-filme.jpg',
  '/media/movies/meu-filme/master.m3u8',
  7200
);
```

## 🎯 Próximos Passos

Ideias para expandir o projeto:

- [ ] **Autenticação**: Implementar login com JWT
- [ ] **Progresso**: Salvar posição de visualização
- [ ] **Continue Assistindo**: Seção na home com progresso
- [ ] **Favoritos**: Sistema de lista pessoal
- [ ] **Busca**: Barra de pesquisa de títulos
- [ ] **Filtros**: Por gênero, ano, duração
- [ ] **Admin Panel**: Cadastro de títulos via interface
- [ ] **Legendas**: Suporte a WebVTT
- [ ] **Multi-áudio**: Troca de faixas de áudio
- [ ] **Perfis**: Múltiplos perfis por conta
- [ ] **Ratings**: Sistema de avaliação (⭐)
- [ ] **Responsividade**: Melhorias mobile

## 🤝 Contribuindo

Contribuições são bem-vindas! Sinta-se à vontade para:

1. Fazer fork do projeto
2. Criar uma branch para sua feature (`git checkout -b feature/MinhaFeature`)
3. Commit suas mudanças (`git commit -m 'Adiciona MinhaFeature'`)
4. Push para a branch (`git push origin feature/MinhaFeature`)
5. Abrir um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## ⚠️ Aviso Legal

Este é um **projeto educacional** criado apenas para fins de aprendizado. 

- ⚠️ Use apenas vídeos com direitos livres (domínio público/Creative Commons)
- ⚠️ Não hospedar conteúdo protegido por direitos autorais
- ⚠️ Não usar em produção sem as devidas licenças e segurança

## 👨‍💻 Autor

**duwalace**

- GitHub: [@duwalace](https://github.com/duwalace)
- Repositório: [mini-netflix](https://github.com/duwalace/mini-netflix)

## 🙏 Agradecimentos

- Netflix - Pela inspiração do design
- Comunidade Open Source
- Desenvolvedores das bibliotecas utilizadas

---

⭐ Se este projeto te ajudou, considere dar uma estrela no GitHub!

**[⬆ Voltar ao topo](#-mini-flix)**
