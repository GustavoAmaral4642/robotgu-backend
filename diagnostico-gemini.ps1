# DIAGNÓSTICO GEMINI - Execute este script

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " DIAGNÓSTICO COMPLETO GEMINI API" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$apiKey = "AIzaSyD_q-JbgnmpZMUcAsVkDZMWWdnR59ivdKw"

# Teste 1: Verificar chave e modelos disponíveis
Write-Host "[1] Testando chave API..." -ForegroundColor Yellow
try {
    $url = "https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey"
    $response = Invoke-RestMethod -Uri $url -Method GET -TimeoutSec 10
    Write-Host "    ✅ Chave VÁLIDA!" -ForegroundColor Green
    Write-Host "    Modelos disponíveis: $($response.models.Count)" -ForegroundColor Green
} catch {
    Write-Host "    ❌ ERRO na chave: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Teste 2: Fazer requisição real (prompt pequeno)
Write-Host ""
Write-Host "[2] Testando requisição simples..." -ForegroundColor Yellow
try {
    $url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey"
    $body = @{
        contents = @(
            @{
                parts = @(
                    @{ text = "Diga apenas: OK" }
                )
            }
        )
    } | ConvertTo-Json -Depth 10

    $startTime = Get-Date
    $response = Invoke-RestMethod -Uri $url -Method POST -Body $body -ContentType "application/json" -TimeoutSec 30
    $duration = ((Get-Date) - $startTime).TotalMilliseconds

    $answer = $response.candidates[0].content.parts[0].text
    Write-Host "    ✅ Requisição OK (${duration}ms)" -ForegroundColor Green
    Write-Host "    Resposta: $answer" -ForegroundColor Green
} catch {
    Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "    Status Code: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red

    if ($_.ErrorDetails) {
        Write-Host "    Detalhes: $($_.ErrorDetails.Message)" -ForegroundColor Red
    }
    exit 1
}

# Teste 3: Prompt médio
Write-Host ""
Write-Host "[3] Testando prompt médio (1000 chars)..." -ForegroundColor Yellow
try {
    $longText = "Conte uma história sobre programação. " * 25  # ~1000 chars
    $body = @{
        contents = @(
            @{
                parts = @(
                    @{ text = $longText }
                )
            }
        )
    } | ConvertTo-Json -Depth 10

    Write-Host "    Tamanho do prompt: $($longText.Length) caracteres" -ForegroundColor Cyan

    $startTime = Get-Date
    $response = Invoke-RestMethod -Uri $url -Method POST -Body $body -ContentType "application/json" -TimeoutSec 60
    $duration = ((Get-Date) - $startTime).TotalMilliseconds

    Write-Host "    ✅ Prompt médio OK (${duration}ms)" -ForegroundColor Green
} catch {
    Write-Host "    ❌ ERRO no prompt médio: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "    Status Code: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red
}

# Teste 4: Verificar quota
Write-Host ""
Write-Host "[4] Informações de quota (estimativa):" -ForegroundColor Yellow
Write-Host "    Limite grátis: 15 requisições/minuto" -ForegroundColor Cyan
Write-Host "    Limite diário: 1500 requisições/dia" -ForegroundColor Cyan
Write-Host "    Se você excedeu, espere 1 minuto" -ForegroundColor Cyan

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " DIAGNÓSTICO COMPLETO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Se todos os testes passaram:" -ForegroundColor Green
Write-Host "  → Problema está NO CÓDIGO da aplicação" -ForegroundColor Green
Write-Host "  → Analise os logs do Spring Boot" -ForegroundColor Green
Write-Host ""
Write-Host "Se teste 2 ou 3 falhou:" -ForegroundColor Yellow
Write-Host "  → Problema está NA API GEMINI" -ForegroundColor Yellow
Write-Host "  → Verifique quota/chave" -ForegroundColor Yellow
Write-Host ""

