# Script para restart com hot reload
Write-Host "Aguardando Spring Boot detectar mudanças e recompilar..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

Write-Host ""
Write-Host "Executando teste..." -ForegroundColor Cyan
.\test-debug-import.ps1

Write-Host ""
Write-Host "Para ver os logs detalhados, verifique o console onde a aplicação está rodando" -ForegroundColor Yellow

