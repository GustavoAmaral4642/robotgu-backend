# 🧪 Script de Teste - Busca Inteligente

Write-Host "`n🎯 TESTE DE BUSCA INTELIGENTE`n" -ForegroundColor Cyan

# Verifica se aplicação está rodando
try {
    $health = Invoke-RestMethod -Uri "http://localhost:8080/chat/subjects" -ErrorAction Stop
    Write-Host "✅ Aplicação rodando!" -ForegroundColor Green
} catch {
    Write-Host "❌ Aplicação NÃO está rodando!" -ForegroundColor Red
    Write-Host "   Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n📊 TESTE 1: Pergunta com keywords claras`n" -ForegroundColor Yellow

$body1 = @{
    subject = "java"
    question = "Como aplicar os princípios SOLID em projetos grandes?"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: java" -ForegroundColor Gray
Write-Host "  Question: Como aplicar os princípios SOLID em projetos grandes?" -ForegroundColor Gray
Write-Host "  Keywords esperadas: [aplicar, princípios, SOLID, projetos, grandes]" -ForegroundColor Gray

try {
    $response1 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body1 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "`n✅ Resposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho: $($response1.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "⚠️  IMPORTANTE: Verifique os LOGS da aplicação!" -ForegroundColor Yellow
    Write-Host "   Procure por: '🧠 Busca inteligente com keywords'" -ForegroundColor Yellow

} catch {
    Write-Host "❌ Erro: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*60) + "`n"

Write-Host "📊 TESTE 2: Pergunta genérica (fallback)`n" -ForegroundColor Yellow

$body2 = @{
    subject = "python"
    question = "Como fazer isso?"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: python" -ForegroundColor Gray
Write-Host "  Question: Como fazer isso?" -ForegroundColor Gray
Write-Host "  Keywords esperadas: [] (vazio - só stopwords)" -ForegroundColor Gray

try {
    $response2 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body2 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "`n✅ Resposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho: $($response2.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "⚠️  IMPORTANTE: Verifique os LOGS da aplicação!" -ForegroundColor Yellow
    Write-Host "   Procure por: 'Pergunta sem keywords relevantes, usando busca normal'" -ForegroundColor Yellow

} catch {
    Write-Host "❌ Erro: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*60) + "`n"

Write-Host "📊 TESTE 3: Keyword específica`n" -ForegroundColor Yellow

$body3 = @{
    subject = "java"
    question = "Exemplo de Singleton Pattern"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: java" -ForegroundColor Gray
Write-Host "  Question: Exemplo de Singleton Pattern" -ForegroundColor Gray
Write-Host "  Keywords esperadas: [Exemplo, Singleton, Pattern]" -ForegroundColor Gray

try {
    $response3 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body3 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "`n✅ Resposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho: $($response3.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "⚠️  IMPORTANTE: Verifique os LOGS da aplicação!" -ForegroundColor Yellow
    Write-Host "   Procure por: '🧠 Busca inteligente com keywords'" -ForegroundColor Yellow

} catch {
    Write-Host "❌ Erro: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*60) + "`n"

Write-Host "✅ TESTES CONCLUÍDOS!`n" -ForegroundColor Green

Write-Host "📋 PRÓXIMOS PASSOS:" -ForegroundColor Cyan
Write-Host "  1. Verifique os LOGS da aplicação" -ForegroundColor White
Write-Host "  2. Procure pelo emoji 🧠 (busca inteligente)" -ForegroundColor White
Write-Host "  3. Compare as keywords extraídas com as esperadas" -ForegroundColor White
Write-Host "  4. Verifique se contextotornou mais relevante`n" -ForegroundColor White

Write-Host "📖 DOCUMENTAÇÃO:" -ForegroundColor Cyan
Write-Host "  Leia: BUSCA_INTELIGENTE_IMPLEMENTADA.md`n" -ForegroundColor White

