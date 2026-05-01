# Script de Teste - Keywords Manuais

Write-Host "`nTESTE DE KEYWORDS MANUAIS`n" -ForegroundColor Cyan

# Verifica se aplicacao esta rodando
try {
    $health = Invoke-RestMethod -Uri "http://localhost:8080/chat/subjects" -ErrorAction Stop
    Write-Host "Aplicacao rodando!" -ForegroundColor Green
} catch {
    Write-Host "Aplicacao NAO esta rodando!" -ForegroundColor Red
    Write-Host "   Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    exit 1
}

Write-Host "`nTESTE 1: COM keywords especificas`n" -ForegroundColor Yellow

$body1 = @{
    subject = "java"
    question = "Como aplicar em projetos reais?"
    keywords = "SOLID principios design"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: java" -ForegroundColor Gray
Write-Host "  Question: Como aplicar em projetos reais?" -ForegroundColor Gray
Write-Host "  Keywords: SOLID principios design" -ForegroundColor Cyan

try {
    $response1 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body1 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "`nResposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho: $($response1.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "VERIFIQUE OS LOGS!" -ForegroundColor Yellow
    Write-Host "   Procure por: 'Busca inteligente com keywords fornecidas: [SOLID, principios, design]'" -ForegroundColor Yellow

} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*70) + "`n"

Write-Host "TESTE 2: SEM keywords (busca normal)`n" -ForegroundColor Yellow

$body2 = @{
    subject = "python"
    question = "Como fazer list comprehension?"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: python" -ForegroundColor Gray
Write-Host "  Question: Como fazer list comprehension?" -ForegroundColor Gray
Write-Host "  Keywords: (nenhuma)" -ForegroundColor Gray

try {
    $response2 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body2 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "`nResposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho: $($response2.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "VERIFIQUE OS LOGS!" -ForegroundColor Yellow
    Write-Host "   Procure por: 'Busca normal (sem keywords)'" -ForegroundColor Yellow

} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*70) + "`n"

Write-Host "TESTE 3: Keywords muito especificas`n" -ForegroundColor Yellow

$body3 = @{
    subject = "java"
    question = "Exemplo pratico?"
    keywords = "Singleton Pattern Factory"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: java" -ForegroundColor Gray
Write-Host "  Question: Exemplo pratico?" -ForegroundColor Gray
Write-Host "  Keywords: Singleton Pattern Factory" -ForegroundColor Cyan

try {
    $response3 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body3 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "`nResposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho: $($response3.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "VERIFIQUE OS LOGS!" -ForegroundColor Yellow
    Write-Host "   Procure por: 'Busca inteligente com keywords fornecidas: [Singleton, Pattern, Factory]'" -ForegroundColor Yellow

} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*70) + "`n"

Write-Host "TESTE 4: Keywords com limite (mais de 5)`n" -ForegroundColor Yellow

$body4 = @{
    subject = "java"
    question = "Quais sao as boas praticas?"
    keywords = "SOLID Clean Code Design Patterns Refactoring TDD DDD Hexagonal"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: java" -ForegroundColor Gray
Write-Host "  Question: Quais sao as boas praticas?" -ForegroundColor Gray
Write-Host "  Keywords: SOLID Clean Code Design Patterns Refactoring TDD DDD Hexagonal" -ForegroundColor Cyan
Write-Host "  (Total: 8 keywords - sera limitado a 5)" -ForegroundColor Gray

try {
    $response4 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body4 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "`nResposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho: $($response4.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "VERIFIQUE OS LOGS!" -ForegroundColor Yellow
    Write-Host "   Procure por: 'Busca inteligente com keywords fornecidas:' (so 5 primeiras)" -ForegroundColor Yellow

} catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*70) + "`n"

Write-Host "TESTES CONCLUIDOS!`n" -ForegroundColor Green

Write-Host "RESUMO DOS TESTES:" -ForegroundColor Cyan
Write-Host "  1. Request COM keywords especificas (SOLID principios design)" -ForegroundColor White
Write-Host "  2. Request SEM keywords (busca normal)" -ForegroundColor White
Write-Host "  3. Keywords tecnicas (Singleton Pattern Factory)" -ForegroundColor White
Write-Host "  4. Keywords com limite (8 keywords -> limitado a 5)`n" -ForegroundColor White

Write-Host "PROXIMOS PASSOS:" -ForegroundColor Cyan
Write-Host "  1. Verifique os LOGS da aplicacao" -ForegroundColor White
Write-Host "  2. Procure por: 'Busca inteligente com keywords fornecidas'" -ForegroundColor White
Write-Host "  3. Compare keywords enviadas vs usadas (limite de 5)" -ForegroundColor White
Write-Host "  4. Verifique se contexto ficou mais relevante`n" -ForegroundColor White

Write-Host "DOCUMENTACAO:" -ForegroundColor Cyan
Write-Host "  Leia: KEYWORDS_MANUAIS.md`n" -ForegroundColor White

Write-Host "DICA:" -ForegroundColor Yellow
Write-Host "  Use keywords ESPECIFICAS (ex: 'SOLID design') em vez de genericas (ex: 'fazer codigo')`n" -ForegroundColor White

