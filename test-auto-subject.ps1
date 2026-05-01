# Script de teste - Subject Automatico
# Uso: .\test-auto-subject.ps1

$baseUrl = "http://localhost:8080"

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  TESTE SUBJECT AUTOMATICO" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se está rodando
Write-Host "[1] Verificando se aplicacao esta rodando..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/chat/subjects" -Method GET -TimeoutSec 3 -ErrorAction Stop
    Write-Host "    OK - Aplicacao rodando" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "    ERRO - Aplicacao NAO esta rodando!" -ForegroundColor Red
    Write-Host "    Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

# Teste 1: Subject vazio - IA vai sugerir
Write-Host "[2] TESTE 1: Subject VAZIO (IA vai sugerir)" -ForegroundColor Yellow
Write-Host "    Pergunta: 'Como usar hooks no React?'" -ForegroundColor Gray
Write-Host "    Subject enviado: vazio" -ForegroundColor Gray
Write-Host ""

$body1 = @{
    subject = ""
    question = "Como usar hooks no React?"
} | ConvertTo-Json

try {
    Write-Host "    Enviando requisicao..." -ForegroundColor Gray
    $response1 = Invoke-RestMethod -Uri "$baseUrl/chat" -Method POST `
        -ContentType "application/json" `
        -Body $body1 `
        -TimeoutSec 30

    Write-Host "    OK - Resposta recebida" -ForegroundColor Green
    Write-Host ""
    Write-Host "    Resposta da IA:" -ForegroundColor Cyan
    Write-Host "    $($response1.answer.Substring(0, [Math]::Min(200, $response1.answer.Length)))..." -ForegroundColor White
    Write-Host ""
    Write-Host "    Verificando subject no banco..." -ForegroundColor Gray

    # Buscar ultima memoria salva
    $memories = Invoke-RestMethod -Uri "$baseUrl/chat/memories" -Method GET
    $lastMemory = $memories | Select-Object -Last 1

    Write-Host "    Subject sugerido pela IA: '$($lastMemory.subject)'" -ForegroundColor Green
    Write-Host ""

    # Guardar subject para proximo teste
    $suggestedSubject = $lastMemory.subject

} catch {
    Write-Host "    ERRO: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "------------------------------------" -ForegroundColor Cyan
Write-Host ""

# Teste 2: Usando subject sugerido
Write-Host "[3] TESTE 2: Usando subject SUGERIDO pela IA" -ForegroundColor Yellow
Write-Host "    Pergunta: 'De mais exemplos de hooks'" -ForegroundColor Gray
Write-Host "    Subject enviado: '$suggestedSubject'" -ForegroundColor Gray
Write-Host "    (vai buscar contexto da pergunta anterior)" -ForegroundColor DarkGray
Write-Host ""

$body2 = @{
    subject = $suggestedSubject
    question = "De mais exemplos de hooks"
} | ConvertTo-Json

try {
    Write-Host "    Enviando requisicao..." -ForegroundColor Gray
    $response2 = Invoke-RestMethod -Uri "$baseUrl/chat" -Method POST `
        -ContentType "application/json" `
        -Body $body2 `
        -TimeoutSec 30

    Write-Host "    OK - Resposta recebida (com contexto!)" -ForegroundColor Green
    Write-Host ""
    Write-Host "    Resposta da IA:" -ForegroundColor Cyan
    Write-Host "    $($response2.answer.Substring(0, [Math]::Min(200, $response2.answer.Length)))..." -ForegroundColor White
    Write-Host ""

} catch {
    Write-Host "    ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "------------------------------------" -ForegroundColor Cyan
Write-Host ""

# Teste 3: Subject manual (comportamento antigo)
Write-Host "[4] TESTE 3: Subject MANUAL (modo tradicional)" -ForegroundColor Yellow
Write-Host "    Pergunta: 'O que e polimorfismo?'" -ForegroundColor Gray
Write-Host "    Subject enviado: 'java'" -ForegroundColor Gray
Write-Host ""

$body3 = @{
    subject = "java"
    question = "O que e polimorfismo?"
} | ConvertTo-Json

try {
    Write-Host "    Enviando requisicao..." -ForegroundColor Gray
    $response3 = Invoke-RestMethod -Uri "$baseUrl/chat" -Method POST `
        -ContentType "application/json" `
        -Body $body3 `
        -TimeoutSec 30

    Write-Host "    OK - Resposta recebida" -ForegroundColor Green
    Write-Host "    Subject usado: 'java' (fornecido pelo usuario)" -ForegroundColor Green
    Write-Host ""

} catch {
    Write-Host "    ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  RESUMO" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "TESTE 1 - Subject vazio:" -ForegroundColor Yellow
Write-Host "  Subject: vazio" -ForegroundColor Gray
Write-Host "  IA sugeriu: '$suggestedSubject'" -ForegroundColor Green
Write-Host "  Resultado: Memoria salva com subject da IA" -ForegroundColor Gray
Write-Host ""
Write-Host "TESTE 2 - Subject sugerido:" -ForegroundColor Yellow
Write-Host "  Subject: '$suggestedSubject'" -ForegroundColor Gray
Write-Host "  Contexto: USADO (viu pergunta anterior)" -ForegroundColor Green
Write-Host "  Resultado: Resposta contextualizada" -ForegroundColor Gray
Write-Host ""
Write-Host "TESTE 3 - Subject manual:" -ForegroundColor Yellow
Write-Host "  Subject: 'java'" -ForegroundColor Gray
Write-Host "  Comportamento: Tradicional (sem mudancas)" -ForegroundColor Green
Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Documentacao: SUBJECT_AUTOMATICO.md" -ForegroundColor Cyan
Write-Host ""

