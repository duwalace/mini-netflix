# 🎬 Como Funciona o Mini-Flix - Guia Completo

## 📊 Arquitetura do Sistema

```
┌─────────────┐         ┌─────────────┐         ┌──────────────┐
│   FRONTEND  │ ──────► │   BACKEND   │ ──────► │   BANCO DE   │
│  (React)    │  HTTP   │  (Express)  │  Prisma │   DADOS      │
│ Port 5174   │  API    │  Port 3001  │         │  (SQLite)    │
└─────────────┘         └─────────────┘         └──────────────┘
```

---

## 🏠 Tela HOME - Como Funciona

### 1️⃣ **Fluxo de Carregamento**

```jsx
// Home.jsx - Linha 12-22
useEffect(() => {
  axios
    .get('http://localhost:3001/api/titles')  // 👈 Chama a API
    .then(({ data }) => {
      setTitles(data)
      setLoading(false)
    })
}, [])
```

**O que acontece:**
1. 📡 Quando a página Home carrega, ela faz uma requisição GET para `http://localhost:3001/api/titles`
2. 🎯 A API retorna uma lista de títulos (filmes/séries) do banco de dados
3. 📦 Os dados são armazenados no estado `titles`
4. 🎨 A interface renderiza os componentes com esses dados

### 2️⃣ **Componentes da Home**

```
HOME
├── Banner (título em destaque)
└── MovieRows (linhas de filmes)
    ├── Adicionados Recentemente
    ├── Populares no mini-flix
    └── Catálogo Completo
```

**Banner (Destaque Principal):**
```jsx
// Home.jsx - Linha 33 e 40
const featuredTitle = titles[0]  // Pega o primeiro título
<Banner title={featuredTitle} />
```
- Mostra o **primeiro título** da lista em destaque
- Exibe nome, descrição e botão "Assistir"

**MovieRow (Linhas de Filmes):**
```jsx
// Home.jsx - Linha 43-44
{recentTitles.length > 0 && (
  <MovieRow title="Adicionados Recentemente" movies={recentTitles} />
)}
```
- Organiza filmes em linhas horizontais scrolláveis
- Cada linha tem setas de navegação esquerda/direita
- Cada filme é um `MovieCard` clicável

### 3️⃣ **Por que NÃO aparece conteúdo?**

```jsx
// Home.jsx - Linha 55-60
{titles.length === 0 && (
  <div className="home-empty">
    <h2>Nenhum título disponível</h2>
    <p>O catálogo está vazio no momento.</p>
  </div>
)}
```

**Possíveis causas:**
- ❌ **API não está rodando** (porta 3001)
- ❌ **Banco de dados está vazio** (sem títulos cadastrados)
- ❌ **Erro de conexão** (verificar console do navegador - F12)

---

## 🎥 Tela WATCH - Como Funciona

### 1️⃣ **Fluxo de Carregamento**

```jsx
// Watch.jsx - Linha 9 e 18-27
const { id } = useParams()  // Pega o ID da URL (/watch/1)

axios
  .get(`http://localhost:3001/api/titles/${id}`)  // 👈 Busca título específico
  .then(({ data }) => {
    setTitle(data)
    setLoading(false)
  })
```

**O que acontece:**
1. 📌 Extrai o ID do filme da URL (ex: `/watch/1`)
2. 📡 Faz requisição GET para `http://localhost:3001/api/titles/1`
3. 🎯 A API retorna os dados daquele título específico
4. 🎬 Monta o player de vídeo com o caminho HLS

### 2️⃣ **Player de Vídeo (HLS)**

```jsx
// Watch.jsx - Linha 64
const videoSrc = `http://localhost:3001${title.hlsPath}`
// Exemplo: http://localhost:3001/media/movies/exemplo/master.m3u8

<VideoPlayer src={videoSrc} title={title.name} />
```

**Como funciona o HLS:**
```
┌──────────────────────────────────────────┐
│ /media/movies/exemplo/                   │
│   ├── master.m3u8  ◄─── Playlist master │
│   ├── v0/index.m3u8     (720p)          │
│   ├── v1/index.m3u8     (480p)          │
│   └── segmentos .ts     (chunks vídeo)   │
└──────────────────────────────────────────┘
```

1. 🎞️ O vídeo é dividido em segmentos pequenos (.ts)
2. 📋 O arquivo `.m3u8` lista esses segmentos
3. 📺 O player (hls.js) baixa e reproduz os segmentos em sequência
4. 🔄 Permite adaptive bitrate (muda qualidade conforme conexão)

### 3️⃣ **Recomendações**

```jsx
// Watch.jsx - Linha 29-38
axios
  .get('http://localhost:3001/api/titles')
  .then(({ data }) => {
    const filtered = data.filter((t) => t.id !== parseInt(id))
    setRecommendations(filtered.slice(0, 6))  // 👈 6 primeiros
  })
```

- Busca todos os títulos
- Remove o título atual da lista
- Mostra até 6 recomendações

---

## 🔧 Backend (API) - Como Funciona

### 1️⃣ **Endpoints Disponíveis**

```javascript
// server/src/index.js

// 📋 Listar todos os títulos
GET /api/titles
// Retorna: [{ id, name, description, coverUrl, hlsPath, duration }]

// 🎬 Buscar título específico
GET /api/titles/:id
// Retorna: { id, name, description, coverUrl, hlsPath, duration }

// 🌱 Criar título de exemplo (SEED)
POST /api/dev/seed
// Cria: "Filme Exemplo" no banco
```

### 2️⃣ **Estrutura do Banco (SQLite)**

```sql
-- Tabela Title
CREATE TABLE "Title" (
    "id"          INTEGER PRIMARY KEY AUTOINCREMENT,
    "name"        TEXT NOT NULL,           -- Nome do filme
    "description" TEXT NOT NULL,           -- Descrição
    "coverUrl"    TEXT NOT NULL,           -- URL da capa
    "hlsPath"     TEXT NOT NULL,           -- Caminho do .m3u8
    "duration"    INTEGER NOT NULL         -- Duração em minutos
);
```

### 3️⃣ **Dados de Exemplo (Seed)**

```javascript
// server/src/index.js - Linha 36-47
{
  name: "Filme Exemplo",
  description: "Conteúdo local em HLS gerado com FFmpeg.",
  coverUrl: "/media/capas/exemplo.jpg",
  hlsPath: "/media/movies/exemplo/master.m3u8",  // 👈 Importante!
  duration: 5400  // 90 minutos
}
```

---

## 🚀 Como Fazer Aparecer Conteúdo

### **Passo a Passo Completo:**

#### 1️⃣ **Iniciar o Backend (API)**

```bash
# Abrir terminal 1
cd server
npm install
npx prisma generate
npx prisma migrate dev --name init
npm run dev
```

✅ Deve aparecer: `API rodando em http://localhost:3001`

#### 2️⃣ **Popular o Banco com Dados (SEED)**

```bash
# Abrir terminal 2 (ou usar Postman/Insomnia)
curl -X POST http://localhost:3001/api/dev/seed
```

✅ Retorna: `{ "id": 1, "name": "Filme Exemplo", ... }`

**OU usando PowerShell:**
```powershell
Invoke-WebRequest -Uri "http://localhost:3001/api/dev/seed" -Method POST
```

#### 3️⃣ **Verificar se os Dados Foram Criados**

```bash
curl http://localhost:3001/api/titles
```

✅ Deve retornar uma lista com pelo menos 1 título

#### 4️⃣ **Iniciar o Frontend**

```bash
# Abrir terminal 3
cd web
npm install
npm run dev
```

✅ Deve abrir automaticamente em `http://localhost:5174`

#### 5️⃣ **Verificar no Navegador**

1. Abra as **DevTools** (F12)
2. Vá na aba **Console**
3. Deve ver:
   - ✅ Sem erros de CORS
   - ✅ Requisições GET para `/api/titles` retornando 200

Se ver erros:
- ❌ `Failed to fetch` → API não está rodando
- ❌ `404 Not Found` → Endpoint errado
- ❌ `CORS error` → Problema de CORS (mas o backend já tem CORS habilitado)

---

## 🎯 Diagrama de Fluxo Completo

```
USUÁRIO ACESSA http://localhost:5174
         │
         ▼
    ┌─────────┐
    │  HOME   │
    └─────────┘
         │
         ├─► useEffect() executa
         │
         ├─► axios.get('http://localhost:3001/api/titles')
         │                      │
         │                      ▼
         │              ┌──────────────┐
         │              │   BACKEND    │
         │              │   Express    │
         │              └──────────────┘
         │                      │
         │                      ├─► prisma.title.findMany()
         │                      │
         │                      ▼
         │              ┌──────────────┐
         │              │   SQLITE     │
         │              │   dev.db     │
         │              └──────────────┘
         │                      │
         │                      ├─► Retorna array de títulos
         │                      │
         ▼                      ▼
    ┌─────────────────────────────┐
    │  setTitles(data)            │
    │  Renderiza:                 │
    │  - Banner (1º título)       │
    │  - MovieRows (todos)        │
    └─────────────────────────────┘
         │
         ├─► Usuário clica em "Assistir"
         │
         ▼
    ┌─────────┐
    │  WATCH  │
    └─────────┘
         │
         ├─► useParams() → id = 1
         │
         ├─► axios.get('http://localhost:3001/api/titles/1')
         │                      │
         │                      ▼
         │              Backend retorna título específico
         │                      │
         ▼                      ▼
    ┌─────────────────────────────┐
    │  VideoPlayer renderiza      │
    │  src = /media/.../master.m3u8│
    │  hls.js carrega e reproduz  │
    └─────────────────────────────┘
```

---

## 🔍 Troubleshooting - Checklist

### ✅ **API está rodando?**
```bash
curl http://localhost:3001/api/titles
# Deve retornar JSON com lista de títulos
```

### ✅ **Banco tem dados?**
```bash
# Ver quantos títulos existem
sqlite3 server/prisma/dev.db "SELECT COUNT(*) FROM Title;"
# Deve retornar > 0
```

### ✅ **Frontend está conectando?**
1. Abrir DevTools (F12)
2. Aba Network
3. Recarregar página
4. Procurar requisição para `/api/titles`
5. Status deve ser `200 OK`

### ✅ **CORS configurado?**
```javascript
// server/src/index.js já tem:
import cors from "cors";
app.use(cors());  // ✅ Permite requisições do frontend
```

---

## 📝 Resumo

### **Por que não aparece conteúdo:**

1. ❌ **Backend não está rodando** → rodar `npm run dev` na pasta `server`
2. ❌ **Banco está vazio** → fazer POST em `/api/dev/seed`
3. ❌ **Vídeo não existe** → precisa converter um vídeo para HLS com FFmpeg
4. ❌ **Porta errada** → API deve estar na 3001, Web na 5174

### **Como resolver:**

1. ✅ Rodar backend primeiro
2. ✅ Popular banco com seed
3. ✅ Rodar frontend
4. ✅ Verificar console do navegador (F12)

**🎉 Quando funcionar, você verá:**
- Banner com "Filme Exemplo"
- 3 linhas de filmes
- Ao clicar, player de vídeo (se houver o arquivo HLS)
