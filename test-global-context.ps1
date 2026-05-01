# Script de teste do parametro useGlobalContext
# Uso: .\test-global-context.ps1

$baseUrl = "http://localhost:8080"

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  TESTE CONTEXTO GLOBAL" -ForegroundColor Cyan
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

# Criar dados de teste
Write-Host "[2] Criando dados de teste..." -ForegroundColor Yellow

Write-Host "    Criando memoria sobre Java..." -ForegroundColor Gray
$body1 = @{
    subject = "java"
    question = "O que e polimorfismo?"
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "$baseUrl/chat" -Method POST `
        -ContentType "application/json" `
        -Body $body1 `
        -TimeoutSec 30 | Out-Null
    Write-Host "    OK - Memoria Java criada" -ForegroundColor Green
} catch {
    Write-Host "    Aviso: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host "    Criando memoria sobre Python..." -ForegroundColor Gray
$body2 = @{
    subject = "python"
    question = "Como funciona list comprehension?"
} | ConvertTo-Json

try {
    Invoke-RestMethod -Uri "$baseUrl/chat" -Method POST `
        -ContentType "application/json" `
        -Body $body2 `
        -TimeoutSec 30 | Out-Null
    Write-Host "    OK - Memoria Python criada" -ForegroundColor Green
} catch {
    Write-Host "    Aviso: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host ""

# Teste 1: Contexto isolado
Write-Host "[3] TESTE 1: Contexto ISOLADO (padrao)" -ForegroundColor Yellow
Write-Host "    Pergunta: 'Compare Java e Python'" -ForegroundColor Gray
Write-Host "    Subject: java" -ForegroundColor Gray
Write-Host "    useGlobalContext: false" -ForegroundColor Gray
Write-Host ""

$body3 = @{
    subject = "java"
    question = "Compare Java e Python em uma linha"
} | ConvertTo-Json

try {
    Write-Host "    Enviando requisicao..." -ForegroundColor Gray
    $response = Invoke-RestMethod -Uri "$baseUrl/chat" -Method POST `
        -ContentType "application/json" `
        -Body $body3 `
        -TimeoutSec 30

    Write-Host "    OK - Resposta recebida:" -ForegroundColor Green
    Write-Host "    $($response.answer)" -ForegroundColor White
    Write-Host ""
    Write-Host "    Nota: A IA viu apenas memorias sobre 'java'" -ForegroundColor DarkGray
} catch {
    Write-Host "    ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "------------------------------------" -ForegroundColor Cyan
Write-Host ""

# Teste 2: Contexto global
Write-Host "[4] TESTE 2: Contexto GLOBAL (novo parametro)" -ForegroundColor Yellow
Write-Host "    Pergunta: 'Compare Java e Python'" -ForegroundColor Gray
Write-Host "    Subject: comparacao" -ForegroundColor Gray
Write-Host "    useGlobalContext: TRUE" -ForegroundColor Green
Write-Host ""

$body4 = @{
    subject = "comparacao"
    question = "Compare Java e Python em uma linha"
} | ConvertTo-Json

try {
    Write-Host "    Enviando requisicao com useGlobalContext=true..." -ForegroundColor Gray
    $response = Invoke-RestMethod -Uri "$baseUrl/chat?useGlobalContext=true" -Method POST `
        -ContentType "application/json" `
        -Body $body4 `
        -TimeoutSec 30

    Write-Host "    OK - Resposta recebida:" -ForegroundColor Green
    Write-Host "    $($response.answer)" -ForegroundColor White
    Write-Host ""
    Write-Host "    Nota: A IA viu TODAS as memorias (java + python)" -ForegroundColor DarkGray
} catch {
    Write-Host "    ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  COMPARACAO DOS RESULTADOS" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Contexto ISOLADO:" -ForegroundColor Yellow
Write-Host "  - Ve apenas memorias do subject 'java'" -ForegroundColor Gray
Write-Host "  - Pode nao ter informacao sobre Python" -ForegroundColor Gray
Write-Host "  - Resposta pode ser generica" -ForegroundColor Gray
Write-Host ""
Write-Host "Contexto GLOBAL:" -ForegroundColor Green
Write-Host "  - Ve memorias de TODOS os subjects" -ForegroundColor Gray
Write-Host "  - Tem acesso ao que foi dito sobre Java E Python" -ForegroundColor Gray
Write-Host "  - Resposta mais contextualizada e precisa" -ForegroundColor Gray
Write-Host ""
Write-Host "Documentacao completa: CONTEXTO_GLOBAL.md" -ForegroundColor Cyan
Write-Host ""

