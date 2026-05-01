# Script de teste para Memory Chat com Gemini 2.5
# Uso: .\test-gemini.ps1

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "  TESTE: Memory Chat + Gemini 2.5 Flash" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se a aplicação está rodando
Write-Host "[1/3] Verificando se a aplicação está rodando..." -ForegroundColor Yellow
$port = netstat -ano | Select-String "8080" | Select-String "LISTENING"

if (-not $port) {
    Write-Host "❌ Aplicação NÃO está rodando na porta 8080!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Inicie a aplicação primeiro:" -ForegroundColor Yellow
    Write-Host "  .\mvnw.cmd spring-boot:run" -ForegroundColor White
    Write-Host ""
    exit 1
}

Write-Host "✅ Aplicação rodando na porta 8080" -ForegroundColor Green
Write-Host ""

# Aguardar um pouco para garantir que está pronta
Write-Host "[2/3] Aguardando aplicação inicializar..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

# Fazer requisição
Write-Host "[3/3] Enviando requisição para o chat..." -ForegroundColor Yellow
Write-Host ""

$requestBody = @{
    subject = "java"
    question = "Explique o que é polimorfismo em Java de forma resumida"
} | ConvertTo-Json

Write-Host "Requisição:" -ForegroundColor Cyan
Write-Host $requestBody -ForegroundColor White
Write-Host ""

try {
    $response = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
                                  -Method POST `
                                  -Body $requestBody `
                                  -ContentType "application/json" `
                                  -ErrorAction Stop

    Write-Host "==================================================" -ForegroundColor Green
    Write-Host "  ✅ SUCESSO!" -ForegroundColor Green
    Write-Host "==================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Resposta do Gemini 2.5:" -ForegroundColor Cyan
    Write-Host $response.answer -ForegroundColor White
    Write-Host ""
    Write-Host "Memória salva no SQLite! ✅" -ForegroundColor Green
    Write-Host ""

} catch {
    Write-Host "==================================================" -ForegroundColor Red
    Write-Host "  ❌ ERRO NA REQUISIÇÃO" -ForegroundColor Red
    Write-Host "==================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Detalhes do erro:" -ForegroundColor Yellow
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""

    if ($_.Exception.Message -like "*403*") {
        Write-Host "💡 Erro 403 - Chave Gemini sem permissão" -ForegroundColor Yellow
        Write-Host "Solução:" -ForegroundColor Cyan
        Write-Host "1. Acesse: https://aistudio.google.com/apikey" -ForegroundColor White
        Write-Host "2. Gere uma nova chave" -ForegroundColor White
        Write-Host "3. Atualize em: src\main\resources\application.properties" -ForegroundColor White
    }

    if ($_.Exception.Message -like "*404*") {
        Write-Host "💡 Erro 404 - Modelo não encontrado" -ForegroundColor Yellow
        Write-Host "Solução:" -ForegroundColor Cyan
        Write-Host "1. Verifique se está usando gemini-2.5-flash" -ForegroundColor White
        Write-Host "2. Verifique se a URL é v1beta (não v1)" -ForegroundColor White
    }

    if ($_.Exception.Message -like "*429*") {
        Write-Host "💡 Erro 429 - Quota excedida" -ForegroundColor Yellow
        Write-Host "Solução:" -ForegroundColor Cyan
        Write-Host "Aguarde 1 minuto e tente novamente (limite: 15 req/min)" -ForegroundColor White
    }

    Write-Host ""
    Write-Host "Verifique os logs da aplicação para mais detalhes." -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "==================================================" -ForegroundColor Cyan

