# 🎬 Script de Inicialização do Mini-Flix
# Este script verifica e inicia o projeto automaticamente

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   MINI-FLIX - Inicialização Automática" -ForegroundColor Cyan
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

# Função para contar títulos no banco
function Get-TitleCount {
    if (Test-Path $dbPath) {
        try {
            $result = sqlite3 $dbPath "SELECT COUNT(*) FROM Title;" 2>$null
            return [int]$result
        }
        catch {
            return -1
        }
    }
    return -1
}

Write-Host "📋 VERIFICANDO PRÉ-REQUISITOS..." -ForegroundColor Yellow
Write-Host ""

# 1. Verificar Node.js
Write-Host "1️⃣  Verificando Node.js..." -NoNewline
try {
    $nodeVersion = node --version 2>$null
    if ($nodeVersion) {
        Write-Host " ✅ $nodeVersion" -ForegroundColor Green
    } else {
        Write-Host " ❌ Node.js não encontrado!" -ForegroundColor Red
        Write-Host "   Instale o Node.js 18+ em: https://nodejs.org" -ForegroundColor Yellow
        exit 1
    }
}
catch {
    Write-Host " ❌ Erro ao verificar Node.js" -ForegroundColor Red
    exit 1
}

# 2. Verificar FFmpeg (opcional)
Write-Host "2️⃣  Verificando FFmpeg..." -NoNewline
try {
    $ffmpegVersion = ffmpeg -version 2>$null | Select-Object -First 1
    if ($ffmpegVersion) {
        Write-Host " ✅ Instalado" -ForegroundColor Green
    } else {
        Write-Host " ⚠️  Não encontrado (necessário para converter vídeos)" -ForegroundColor Yellow
    }
}
catch {
    Write-Host " ⚠️  Não encontrado (necessário para converter vídeos)" -ForegroundColor Yellow
}

# 3. Verificar dependências do servidor
Write-Host "3️⃣  Verificando dependências do servidor..." -NoNewline
if (Test-Path (Join-Path $serverPath "node_modules")) {
    Write-Host " ✅ Instaladas" -ForegroundColor Green
} else {
    Write-Host " ⚠️  Não instaladas" -ForegroundColor Yellow
    Write-Host "   Instalando dependências do servidor..." -ForegroundColor Cyan
    Push-Location $serverPath
    npm install
    npx prisma generate
    Pop-Location
    Write-Host "   ✅ Dependências instaladas!" -ForegroundColor Green
}

# 4. Verificar banco de dados
Write-Host "4️⃣  Verificando banco de dados..." -NoNewline
if (Test-Path $dbPath) {
    Write-Host " ✅ Existe" -ForegroundColor Green
    
    $titleCount = Get-TitleCount
    if ($titleCount -eq 0) {
        Write-Host "   ⚠️  Banco está vazio (0 títulos)" -ForegroundColor Yellow
    } elseif ($titleCount -gt 0) {
        Write-Host "   ✅ Contém $titleCount título(s)" -ForegroundColor Green
    }
} else {
    Write-Host " ⚠️  Não existe" -ForegroundColor Yellow
    Write-Host "   Criando banco de dados..." -ForegroundColor Cyan
    Push-Location $serverPath
    npx prisma migrate dev --name init
    Pop-Location
    Write-Host "   ✅ Banco criado!" -ForegroundColor Green
}

# 5. Verificar dependências do web
Write-Host "5️⃣  Verificando dependências do web..." -NoNewline
if (Test-Path (Join-Path $webPath "node_modules")) {
    Write-Host " ✅ Instaladas" -ForegroundColor Green
} else {
    Write-Host " ⚠️  Não instaladas" -ForegroundColor Yellow
    Write-Host "   Instalando dependências do web..." -ForegroundColor Cyan
    Push-Location $webPath
    npm install
    Pop-Location
    Write-Host "   ✅ Dependências instaladas!" -ForegroundColor Green
}

# 6. Verificar portas
Write-Host "6️⃣  Verificando portas..." -ForegroundColor Yellow
Write-Host "   🔌 Porta 3001 (API)..." -NoNewline
if (Test-Port 3001) {
    Write-Host " ⚠️  Em uso" -ForegroundColor Yellow
} else {
    Write-Host " ✅ Disponível" -ForegroundColor Green
}

Write-Host "   🔌 Porta 5174 (Web)..." -NoNewline
if (Test-Port 5174) {
    Write-Host " ⚠️  Em uso" -ForegroundColor Yellow
} else {
    Write-Host " ✅ Disponível" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   🚀 INICIANDO SERVIÇOS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Perguntar se deseja popular o banco
$titleCount = Get-TitleCount
if ($titleCount -eq 0) {
    Write-Host "⚠️  O banco de dados está vazio!" -ForegroundColor Yellow
    Write-Host ""
    $response = Read-Host "Deseja criar dados de exemplo? (S/N)"
    
    if ($response -eq "S" -or $response -eq "s") {
        Write-Host ""
        Write-Host "📡 Iniciando API temporariamente para popular dados..." -ForegroundColor Cyan
        
        # Iniciar API em background
        Push-Location $serverPath
        $apiJob = Start-Job -ScriptBlock {
            param($path)
            Set-Location $path
            npm run dev
        } -ArgumentList $serverPath
        Pop-Location
        
        Write-Host "   Aguardando API iniciar..." -NoNewline
        Start-Sleep -Seconds 5
        Write-Host " ✅" -ForegroundColor Green
        
        Write-Host "   Criando título de exemplo..." -NoNewline
        try {
            $result = Invoke-WebRequest -Uri "http://localhost:3001/api/dev/seed" -Method POST -UseBasicParsing 2>$null
            Write-Host " ✅" -ForegroundColor Green
            Write-Host "   Título criado: " -NoNewline
            Write-Host "Filme Exemplo" -ForegroundColor Green
        }
        catch {
            Write-Host " ❌ Erro ao criar título" -ForegroundColor Red
        }
        
        Write-Host "   Parando API temporária..." -NoNewline
        Stop-Job $apiJob
        Remove-Job $apiJob
        Write-Host " ✅" -ForegroundColor Green
        Write-Host ""
    }
}

Write-Host ""
Write-Host "🎬 Iniciando serviços..." -ForegroundColor Green
Write-Host ""
Write-Host "   📡 Backend (API) será iniciado na porta 3001" -ForegroundColor Cyan
Write-Host "   🌐 Frontend (Web) será iniciado na porta 5174" -ForegroundColor Cyan
Write-Host ""
Write-Host "🔴 Para parar os serviços, pressione Ctrl+C" -ForegroundColor Red
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Start-Sleep -Seconds 2

# Iniciar backend em nova janela
Write-Host "🚀 Iniciando Backend..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$serverPath'; Write-Host '🎬 MINI-FLIX API' -ForegroundColor Cyan; Write-Host 'Porta: 3001' -ForegroundColor Yellow; Write-Host ''; npm run dev"

Start-Sleep -Seconds 3

# Iniciar frontend em nova janela
Write-Host "🚀 Iniciando Frontend..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$webPath'; Write-Host '🎬 MINI-FLIX WEB' -ForegroundColor Cyan; Write-Host 'Porta: 5174' -ForegroundColor Yellow; Write-Host ''; npm run dev"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   ✅ PROJETO INICIADO COM SUCESSO!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📱 Acesse em: " -NoNewline
Write-Host "http://localhost:5174" -ForegroundColor Yellow
Write-Host ""
Write-Host "📚 API disponível em: " -NoNewline
Write-Host "http://localhost:3001/api/titles" -ForegroundColor Yellow
Write-Host ""
Write-Host "💡 Dicas:" -ForegroundColor Cyan
Write-Host "   - Use Ctrl+C nas janelas para parar os serviços" -ForegroundColor Gray
Write-Host "   - Consulte COMO_FUNCIONA.md para entender o projeto" -ForegroundColor Gray
Write-Host "   - Veja README.md para converter vídeos com FFmpeg" -ForegroundColor Gray
Write-Host ""

