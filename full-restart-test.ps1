# Script completo: Restart + Test com logs
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  RESTART + TEST DEBUG" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# 1. Matar processo na porta 8080
Write-Host "[1/4] Parando processo na porta 8080..." -ForegroundColor Yellow
$port = 8080
$connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
if ($connections) {
    $processId = $connections[0].OwningProcess
    Write-Host "      Matando processo $processId..." -ForegroundColor Gray
    Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    Write-Host "      OK" -ForegroundColor Green
} else {
    Write-Host "      Nenhum processo rodando" -ForegroundColor Gray
}
Write-Host ""

# 2. Iniciar aplicação em background
Write-Host "[2/4] Iniciando aplicacao em background..." -ForegroundColor Yellow
$job = Start-Job -ScriptBlock {
    Set-Location "D:\Desenvolvimento\Projetos\Freelancer\RobotGu"
    & ".\mvnw.cmd" "spring-boot:run" 2>&1
}
Write-Host "      Job ID: $($job.Id)" -ForegroundColor Gray
Write-Host ""

# 3. Aguardar inicialização
Write-Host "[3/4] Aguardando inicializacao (20s)..." -ForegroundColor Yellow
for ($i = 20; $i -gt 0; $i--) {
    Write-Host "      $i..." -ForegroundColor Gray -NoNewline
    Start-Sleep -Seconds 1
    Write-Host "`r" -NoNewline
}
Write-Host "      Pronto!" -ForegroundColor Green
Write-Host ""

# 4. Executar teste
Write-Host "[4/4] Executando teste..." -ForegroundColor Yellow
Write-Host ""
.\test-debug-import.ps1

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Para ver os LOGSdetalhados:" -ForegroundColor Yellow
Write-Host "  Receive-Job -Id $($job.Id) -Keep" -ForegroundColor White
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Capturar logs do job
Write-Host "Logs da aplicacao (ultimas 50 linhas):" -ForegroundColor Cyan
$logs = Receive-Job -Id $job.Id -Keep
$logs | Select-Object -Last 50

Write-Host ""
Write-Host "Para parar a aplicacao:" -ForegroundColor Yellow
Write-Host "  Stop-Job -Id $($job.Id); Remove-Job -Id $($job.Id)" -ForegroundColor White
Write-Host ""

