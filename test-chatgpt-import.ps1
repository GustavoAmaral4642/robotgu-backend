# ==========================================
# TESTE DE IMPORTAÇÃO - Arquivo ChatGPT
# ==========================================

$ErrorActionPreference = "Continue"

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  TESTE IMPORTAÇÃO CHATGPT" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Configurações
$baseUrl = "http://localhost:8080"
$chatgptFile = "D:\Desenvolvimento\Projetos\Freelancer\RobotGu\RobotGu\f195558ec5e4dc39b4997eb5aef405387553e4e39d38fea654c8042e758518cd-2026-04-27-11-31-13-369d49c3e6374eeca233cfb375500307\conversations.json"

# 1. Verificar se aplicação está rodando
Write-Host "[1] Verificando se aplicação está rodando..." -ForegroundColor Yellow
try {
    $healthCheck = Invoke-RestMethod -Uri "$baseUrl/chat/subjects" -Method GET -ErrorAction Stop
    Write-Host "    OK - Aplicação rodando!" -ForegroundColor Green
} catch {
    Write-Host "    ERRO - Aplicação não está rodando!" -ForegroundColor Red
    Write-Host "    Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    exit 1
}
Write-Host ""

# 2. Verificar se arquivo existe
Write-Host "[2] Verificando arquivo..." -ForegroundColor Yellow
if (!(Test-Path $chatgptFile)) {
    Write-Host "    ERRO - Arquivo não encontrado: $chatgptFile" -ForegroundColor Red
    exit 1
}

$fileSize = (Get-Item $chatgptFile).Length
$fileSizeMB = [math]::Round($fileSize / 1MB, 2)
Write-Host "    OK - Arquivo encontrado!" -ForegroundColor Green
Write-Host "    Tamanho: $fileSizeMB MB" -ForegroundColor Gray
Write-Host ""

# 3. Ler arquivo e verificar formato
Write-Host "[3] Lendo e validando JSON..." -ForegroundColor Yellow
try {
    $jsonContent = Get-Content $chatgptFile -Raw -Encoding UTF8
    $jsonObject = $jsonContent | ConvertFrom-Json

    if ($jsonObject -is [Array]) {
        $totalConversas = $jsonObject.Count
        Write-Host "    OK - JSON válido!" -ForegroundColor Green
        Write-Host "    Total de conversas no arquivo: $totalConversas" -ForegroundColor Gray
    } else {
        Write-Host "    ERRO - Formato inesperado (não é array)" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "    ERRO - JSON inválido: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
Write-Host ""

# 4. Confirmar importação
Write-Host "[4] ATENÇÃO!" -ForegroundColor Red
Write-Host "    Arquivo: $fileSizeMB MB" -ForegroundColor Gray
Write-Host "    Conversas: $totalConversas" -ForegroundColor Gray
Write-Host ""
$confirm = Read-Host "    Deseja importar? (S/N)"
if ($confirm -ne "S" -and $confirm -ne "s") {
    Write-Host "    Importação cancelada." -ForegroundColor Yellow
    exit 0
}
Write-Host ""

# 5. Importar (dividir em lotes se necessário)
$batchSize = 50  # Máximo 50 conversas por vez
$totalBatches = [math]::Ceiling($totalConversas / $batchSize)

Write-Host "[5] Importando em $totalBatches lote(s)..." -ForegroundColor Yellow
Write-Host ""

$totalImported = 0
$totalDuplicates = 0
$totalErrors = 0

for ($batch = 0; $batch -lt $totalBatches; $batch++) {
    $start = $batch * $batchSize
    $end = [math]::Min(($batch + 1) * $batchSize, $totalConversas)
    $currentBatch = $jsonObject[$start..($end-1)]

    Write-Host "    Lote $($batch+1)/$totalBatches (conversas $start-$($end-1))..." -NoNewline

    try {
        # Converte para formato esperado
        $importRequest = @{
            conversations = $currentBatch
        } | ConvertTo-Json -Depth 20 -Compress

        $startTime = Get-Date
        $result = Invoke-RestMethod -Uri "$baseUrl/chat/import" `
            -Method POST `
            -ContentType "application/json; charset=utf-8" `
            -Body $importRequest `
            -ErrorAction Stop
        $duration = ((Get-Date) - $startTime).TotalSeconds

        $totalImported += $result.memoriesImported
        $totalDuplicates += $result.duplicatesSkipped
        $totalErrors += $result.errors.Count

        Write-Host " OK ($($result.memoriesImported) imported, $($result.duplicatesSkipped) skipped, $($duration)s)" -ForegroundColor Green

        if ($result.errors.Count -gt 0) {
            Write-Host "      Erros: $($result.errors.Count)" -ForegroundColor Yellow
            $result.errors | ForEach-Object {
                Write-Host "        - Conversa $($_.conversationIndex): $($_.error)" -ForegroundColor Gray
            }
        }

        # Delay entre lotes para evitar sobrecarga
        if ($batch -lt $totalBatches - 1) {
            Start-Sleep -Seconds 1
        }

    } catch {
        Write-Host " ERRO" -ForegroundColor Red
        Write-Host "      $($_.Exception.Message)" -ForegroundColor Gray
        $totalErrors++
    }
}

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  RESULTADO FINAL" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Total importado:  $totalImported memórias" -ForegroundColor Green
Write-Host "Duplicatas:       $totalDuplicates" -ForegroundColor Yellow
Write-Host "Erros:            $totalErrors" -ForegroundColor $(if ($totalErrors -gt 0) { "Red" } else { "Green" })
Write-Host ""

# 6. Verificar no banco
Write-Host "[6] Verificando banco de dados..." -ForegroundColor Yellow
try {
    $subjects = Invoke-RestMethod -Uri "$baseUrl/chat/subjects" -Method GET
    $memories = Invoke-RestMethod -Uri "$baseUrl/chat/memories" -Method GET

    Write-Host "    Assuntos únicos: $($subjects.Count)" -ForegroundColor Gray
    Write-Host "    Total de memórias: $($memories.Count)" -ForegroundColor Gray
} catch {
    Write-Host "    Erro ao verificar: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "Importação concluída!" -ForegroundColor Green
Write-Host ""

