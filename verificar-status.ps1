# 🔍 Script de Verificação do Status do Mini-Flix

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   🔍 MINI-FLIX - Verificação de Status" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$projectRoot = $PSScriptRoot
$serverPath = Join-Path $projectRoot "server"
$webPath = Join-Path $projectRoot "web"
$dbPath = Join-Path $serverPath "prisma\dev.db"

# Função para verificar se uma porta está em uso
function Test-Port {
    param([int]$Port)
    $connection = New-Object System.Net.Sockets.TcpClient
    try {
        $connection.Connect("localhost", $Port)
        $connection.Close()
        return $true
    }
    catch {
        return $false
    }
}

# Cabeçalho
Write-Host "📍 Localização: $projectRoot" -ForegroundColor Gray
Write-Host ""

# 1. Verificar Node.js
Write-Host "1️⃣  Node.js" -ForegroundColor Yellow
try {
    $nodeVersion = node --version 2>$null
    if ($nodeVersion) {
        Write-Host "   Status: " -NoNewline
        Write-Host "✅ Instalado" -ForegroundColor Green
        Write-Host "   Versão: $nodeVersion" -ForegroundColor Gray
    } else {
        Write-Host "   Status: " -NoNewline
        Write-Host "❌ Não encontrado" -ForegroundColor Red
        Write-Host "   Ação:   Instale em https://nodejs.org" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "   Status: " -NoNewline
    Write-Host "❌ Erro ao verificar" -ForegroundColor Red
}
Write-Host ""

# 2. Verificar Backend
Write-Host "2️⃣  Backend (API)" -ForegroundColor Yellow
Write-Host "   Pasta:  $serverPath" -ForegroundColor Gray

# Verificar node_modules
if (Test-Path (Join-Path $serverPath "node_modules")) {
    Write-Host "   Deps:   " -NoNewline
    Write-Host "✅ Instaladas" -ForegroundColor Green
} else {
    Write-Host "   Deps:   " -NoNewline
    Write-Host "❌ Não instaladas" -ForegroundColor Red
    Write-Host "   Ação:   Execute: cd server && npm install" -ForegroundColor Yellow
}

# Verificar porta 3001
if (Test-Port 3001) {
    Write-Host "   Porta:  " -NoNewline
    Write-Host "✅ 3001 ATIVA" -ForegroundColor Green
    Write-Host "   Status: " -NoNewline
    Write-Host "🟢 RODANDO" -ForegroundColor Green
    
    # Testar endpoint
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3001/api/titles" -Method GET -UseBasicParsing -TimeoutSec 2
        $titles = $response.Content | ConvertFrom-Json
        Write-Host "   API:    " -NoNewline
        Write-Host "✅ Respondendo" -ForegroundColor Green
        Write-Host "   Títulos: $($titles.Count) no banco" -ForegroundColor Gray
    }
    catch {
        Write-Host "   API:    " -NoNewline
        Write-Host "⚠️  Não responde" -ForegroundColor Yellow
    }
} else {
    Write-Host "   Porta:  " -NoNewline
    Write-Host "❌ 3001 LIVRE" -ForegroundColor Red
    Write-Host "   Status: " -NoNewline
    Write-Host "🔴 NÃO ESTÁ RODANDO" -ForegroundColor Red
    Write-Host "   Ação:   Execute: cd server && npm run dev" -ForegroundColor Yellow
}
Write-Host ""

# 3. Verificar Banco de Dados
Write-Host "3️⃣  Banco de Dados (SQLite)" -ForegroundColor Yellow
Write-Host "   Arquivo: $dbPath" -ForegroundColor Gray

if (Test-Path $dbPath) {
    Write-Host "   Status:  " -NoNewline
    Write-Host "✅ Existe" -ForegroundColor Green
    
    # Tentar contar títulos
    try {
        # Verificar se sqlite3 está disponível
        $sqliteCheck = Get-Command sqlite3 -ErrorAction SilentlyContinue
        if ($sqliteCheck) {
            $count = sqlite3 $dbPath "SELECT COUNT(*) FROM Title;" 2>$null
            Write-Host "   Títulos: $count registrado(s)" -ForegroundColor Gray
            
            if ([int]$count -eq 0) {
                Write-Host "   Alerta:  " -NoNewline
                Write-Host "⚠️  Banco está vazio!" -ForegroundColor Yellow
                Write-Host "   Ação:    Execute: Invoke-WebRequest -Uri 'http://localhost:3001/api/dev/seed' -Method POST" -ForegroundColor Yellow
                Write-Host "            (Com a API rodando)" -ForegroundColor Gray
            }
        } else {
            Write-Host "   Info:    SQLite CLI não disponível (não é obrigatório)" -ForegroundColor Gray
        }
    }
    catch {
        Write-Host "   Info:    Não foi possível contar registros" -ForegroundColor Gray
    }
} else {
    Write-Host "   Status:  " -NoNewline
    Write-Host "❌ Não existe" -ForegroundColor Red
    Write-Host "   Ação:    Execute: cd server && npx prisma migrate dev --name init" -ForegroundColor Yellow
}
Write-Host ""

# 4. Verificar Frontend
Write-Host "4️⃣  Frontend (Web)" -ForegroundColor Yellow
Write-Host "   Pasta:  $webPath" -ForegroundColor Gray

# Verificar node_modules
if (Test-Path (Join-Path $webPath "node_modules")) {
    Write-Host "   Deps:   " -NoNewline
    Write-Host "✅ Instaladas" -ForegroundColor Green
} else {
    Write-Host "   Deps:   " -NoNewline
    Write-Host "❌ Não instaladas" -ForegroundColor Red
    Write-Host "   Ação:   Execute: cd web && npm install" -ForegroundColor Yellow
}

# Verificar porta 5174
if (Test-Port 5174) {
    Write-Host "   Porta:  " -NoNewline
    Write-Host "✅ 5174 ATIVA" -ForegroundColor Green
    Write-Host "   Status: " -NoNewline
    Write-Host "🟢 RODANDO" -ForegroundColor Green
    Write-Host "   Acesso: " -NoNewline
    Write-Host "http://localhost:5174" -ForegroundColor Cyan
} else {
    Write-Host "   Porta:  " -NoNewline
    Write-Host "❌ 5174 LIVRE" -ForegroundColor Red
    Write-Host "   Status: " -NoNewline
    Write-Host "🔴 NÃO ESTÁ RODANDO" -ForegroundColor Red
    Write-Host "   Ação:   Execute: cd web && npm run dev" -ForegroundColor Yellow
}

# Verificar cache do Vite
$viteCache = Join-Path $webPath "node_modules\.vite"
if (Test-Path $viteCache) {
    Write-Host "   Cache:  " -NoNewline
    Write-Host "⚠️  Existe (pode causar conflitos)" -ForegroundColor Yellow
    Write-Host "   Ação:   Se tiver problemas, delete: $viteCache" -ForegroundColor Gray
}

Write-Host ""

# 5. Resumo e Diagnóstico
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   📊 RESUMO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$apiRunning = Test-Port 3001
$webRunning = Test-Port 5174

if ($apiRunning -and $webRunning) {
    Write-Host "✅ Tudo funcionando!" -ForegroundColor Green
    Write-Host ""
    Write-Host "🌐 Acesse: http://localhost:5174" -ForegroundColor Cyan
    Write-Host "📡 API:    http://localhost:3001/api/titles" -ForegroundColor Cyan
} elseif ($apiRunning -and -not $webRunning) {
    Write-Host "⚠️  Backend rodando, mas Frontend parado" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "👉 Execute: cd web && npm run dev" -ForegroundColor Cyan
} elseif (-not $apiRunning -and $webRunning) {
    Write-Host "⚠️  Frontend rodando, mas Backend parado" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "⚠️  O site não vai carregar conteúdo sem a API!" -ForegroundColor Red
    Write-Host ""
    Write-Host "👉 Execute: cd server && npm run dev" -ForegroundColor Cyan
} else {
    Write-Host "❌ Nenhum serviço rodando" -ForegroundColor Red
    Write-Host ""
    Write-Host "👉 Para iniciar tudo de uma vez:" -ForegroundColor Cyan
    Write-Host "   .\iniciar-projeto.ps1" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "👉 Ou manualmente:" -ForegroundColor Cyan
    Write-Host "   Terminal 1: cd server && npm run dev" -ForegroundColor Yellow
    Write-Host "   Terminal 2: cd web && npm run dev" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 6. Verificar processos Node
Write-Host "💡 Processos Node.js ativos:" -ForegroundColor Cyan
$nodeProcesses = Get-Process -Name node -ErrorAction SilentlyContinue
if ($nodeProcesses) {
    $nodeProcesses | ForEach-Object {
        Write-Host "   🔹 PID $($_.Id) | Iniciado: $($_.StartTime)" -ForegroundColor Gray
    }
    Write-Host ""
    Write-Host "   Para matar todos: taskkill /F /IM node.exe" -ForegroundColor Yellow
} else {
    Write-Host "   Nenhum processo Node rodando" -ForegroundColor Gray
}

Write-Host ""
Write-Host "📚 Consulte COMO_FUNCIONA.md para entender o projeto" -ForegroundColor Gray
Write-Host ""
