# 🚀 Mini-Flix - Guia Rápido

## ⚡ Como Rodar (Passo a Passo)

### 1. Verificar Status
```powershell
.\verificar-status.ps1
```
Este script mostra se está tudo OK ou o que falta fazer.

### 2. Iniciar Tudo Automaticamente
```powershell
.\iniciar-projeto.ps1
```
Este script inicia backend e frontend automaticamente em janelas separadas.

### 3. Ou Iniciar Manualmente

**Terminal 1 - Backend:**
```powershell
cd server
npm run dev
```
Aguarde aparecer: `API rodando em http://localhost:3001`

**Terminal 2 - Criar dados (primeira vez):**
```powershell
# PowerShell
Invoke-WebRequest -Uri "http://localhost:3001/api/dev/seed" -Method POST

# OU usar curl
curl -X POST http://localhost:3001/api/dev/seed
```

**Terminal 3 - Frontend:**
```powershell
cd web
npm run dev
```
O navegador abre automaticamente em `http://localhost:5174`

---

## 🎯 Por que não aparece conteúdo?

### ❌ Problema: Tela em branco ou "Nenhum título disponível"

**Causa 1: API não está rodando**
```powershell
# Verificar se porta 3001 está ativa
Test-NetConnection -ComputerName localhost -Port 3001
```
✅ **Solução:** Rodar `cd server && npm run dev`

**Causa 2: Banco está vazio**
```powershell
# Verificar quantos títulos existem
sqlite3 server/prisma/dev.db "SELECT COUNT(*) FROM Title;"
```
✅ **Solução:** Popular banco com seed:
```powershell
Invoke-WebRequest -Uri "http://localhost:3001/api/dev/seed" -Method POST
```

**Causa 3: Erro de conexão**
- Abra DevTools (F12) → Console
- Procure por erros em vermelho
- Se ver "Failed to fetch", a API não está rodando

---

## 🔍 Fluxo Simplificado

```
┌─────────────────────────────────────────────────┐
│  1. Usuário acessa http://localhost:5174        │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  2. Home.jsx carrega                            │
│     useEffect() → axios.get('/api/titles')      │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  3. Requisição vai para:                        │
│     http://localhost:3001/api/titles            │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  4. Backend (Express) recebe                    │
│     Consulta: prisma.title.findMany()           │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  5. Banco SQLite retorna lista de títulos       │
│     [ { id: 1, name: "...", ... } ]             │
└──────────────────┬──────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────┐
│  6. Frontend renderiza:                         │
│     - Banner com 1º título                      │
│     - MovieRows com todos os títulos            │
└─────────────────────────────────────────────────┘
```

---

## 📱 Estrutura dos Componentes

### **Tela HOME:**
```
Home.jsx
├── Banner (destaque principal)
│   └── Mostra o primeiro título da lista
│
└── MovieRows (linhas de filmes)
    ├── "Adicionados Recentemente" (6 primeiros)
    ├── "Populares" (6 últimos)
    └── "Catálogo Completo" (todos)
```

### **Tela WATCH:**
```
Watch.jsx
├── VideoPlayer (player HLS)
│   └── Carrega o vídeo do caminho /media/...
│
├── Informações do título
│   ├── Nome
│   ├── Descrição
│   ├── Duração
│   └── Botões de ação
│
└── Recomendações (6 títulos similares)
```

---

## 🛠️ Comandos Úteis

### Limpar cache e recomeçar:
```powershell
# Parar todos os processos Node
taskkill /F /IM node.exe

# Limpar cache do Vite
Remove-Item -Recurse -Force web\node_modules\.vite

# Reiniciar
cd web
npm run dev
```

### Ver logs da API:
```powershell
# A API mostra as requisições recebidas
# Exemplo:
# GET /api/titles → 200 OK
# GET /api/titles/1 → 200 OK
```

### Verificar o que tem no banco:
```powershell
# Entrar no SQLite
sqlite3 server\prisma\dev.db

# Listar títulos
SELECT * FROM Title;

# Sair
.exit
```

### Adicionar mais títulos:
```powershell
# O endpoint seed só cria 1 título
# Para adicionar mais, chame múltiplas vezes ou modifique o backend

curl -X POST http://localhost:3001/api/dev/seed
curl -X POST http://localhost:3001/api/dev/seed
curl -X POST http://localhost:3001/api/dev/seed
```

---

## 🎬 Para Adicionar Vídeos Reais

### 1. Converter vídeo para HLS:
```bash
# Criar pasta
mkdir server\media\movies\meu-filme

# Converter (simples)
ffmpeg -i video.mp4 -codec:v h264 -codec:a aac -start_number 0 -hls_time 6 -hls_list_size 0 -f hls server\media\movies\meu-filme\master.m3u8
```

### 2. Adicionar no banco:
```sql
-- Conectar ao banco
sqlite3 server\prisma\dev.db

-- Inserir título
INSERT INTO Title (name, description, coverUrl, hlsPath, duration)
VALUES (
  'Meu Filme',
  'Descrição do meu filme',
  '/media/capas/meu-filme.jpg',
  '/media/movies/meu-filme/master.m3u8',
  7200
);
```

### 3. Pronto!
Recarregue a página e o filme aparecerá.

---

## ❓ FAQ

**Q: Por que abre o projeto "ecoselect"?**
R: Era um problema de cache do Vite. Foi resolvido limpando o cache e atualizando o `vite.config.js`.

**Q: Como sei se a API está rodando?**
R: Execute `.\verificar-status.ps1` ou acesse http://localhost:3001/api/titles no navegador.

**Q: O vídeo não carrega, mas o player aparece**
R: O arquivo HLS (`.m3u8`) não existe. Você precisa converter um vídeo com FFmpeg primeiro.

**Q: Posso usar porta diferente?**
R: Sim! Edite:
- Backend: `server/.env` → `PORT=3002`
- Frontend: `web/vite.config.js` → `port: 5175`
- E atualize as URLs nas chamadas axios

**Q: Como parar os servidores?**
R: Pressione `Ctrl+C` na janela do terminal onde está rodando.

**Q: Como resetar tudo?**
R: 
```powershell
# Parar processos
taskkill /F /IM node.exe

# Deletar banco
Remove-Item server\prisma\dev.db

# Recriar banco
cd server
npx prisma migrate dev --name init

# Popular novamente
curl -X POST http://localhost:3001/api/dev/seed
```

---

## 📚 Arquivos de Ajuda

- `COMO_FUNCIONA.md` - Explicação detalhada de toda a arquitetura
- `README.md` - Instruções originais do projeto
- `verificar-status.ps1` - Script para checar status
- `iniciar-projeto.ps1` - Script para iniciar tudo automaticamente

---

## 🎉 Tudo Funcionando?

Se você vê:
- ✅ Banner com "Filme Exemplo"
- ✅ 3 linhas de filmes
- ✅ Ao clicar, vai para tela de Watch

**Parabéns! Está tudo OK!** 🎊

Agora você pode:
1. Adicionar seus próprios vídeos
2. Customizar a interface
3. Adicionar funcionalidades (autenticação, favoritos, etc.)

