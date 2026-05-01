# Teste Simples de Keywords
Write-Host "`n=== TESTE DE KEYWORDS MANUAIS ===`n" -ForegroundColor Cyan

# Teste 1: COM keywords
Write-Host "TESTE 1: Request COM keywords" -ForegroundColor Yellow
$body1 = '{"subject":"java","question":"Como aplicar?","keywords":"SOLID design"}'

Write-Host "Request: $body1" -ForegroundColor Gray

try {
    $resp1 = Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body1 -ContentType "application/json"
    Write-Host "OK! Resposta: $($resp1.answer.Substring(0, 100))..." -ForegroundColor Green
} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*60) + "`n"

# Teste 2: SEM keywords
Write-Host "TESTE 2: Request SEM keywords" -ForegroundColor Yellow
$body2 = '{"subject":"python","question":"O que e list comprehension?"}'

Write-Host "Request: $body2" -ForegroundColor Gray

try {
    $resp2 = Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body2 -ContentType "application/json"
    Write-Host "OK! Resposta: $($resp2.answer.Substring(0, 100))..." -ForegroundColor Green
} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== FIM DOS TESTES ===`n" -ForegroundColor Cyan
Write-Host "Verifique os logs da aplicacao para ver as keywords usadas!" -ForegroundColor Yellow

