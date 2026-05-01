# ⚡ TESTE FINAL - Importação ChatGPT CORRIGIDA

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  TESTE FINAL - IMPORTAÇÃO CORRIGIDA" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se aplicação está rodando
Write-Host "Verificando aplicação..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/chat/subjects" `
        -Method GET `
        -TimeoutSec 3 `
        -UseBasicParsing `
        -ErrorAction Stop

    Write-Host "✓ Aplicação RODANDO" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "✗ Aplicação NÃO ESTÁ RODANDO!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Execute em outro terminal:" -ForegroundColor Yellow
    Write-Host "  .\mvnw.cmd spring-boot:run" -ForegroundColor White
    Write-Host ""
    exit 1
}

# Menu
Write-Host "Escolha o teste:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1 - Debug (apenas analisa, NÃO importa)" -ForegroundColor White
Write-Host "2 - Importar arquivo pequeno (3 conversas)" -ForegroundColor White
Write-Host "3 - Importar arquivo REAL (302 conversas)" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Digite sua escolha (1-3)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Executando análise de DEBUG..." -ForegroundColor Yellow
        Write-Host ""
        .\test-debug-only.ps1
    }
    "2" {
        Write-Host ""
        Write-Host "Importando arquivo pequeno..." -ForegroundColor Yellow
        Write-Host ""
        & ".\test-import-conversations-fixed.ps1" -NonInteractive -Choice 1
    }
    "3" {
        Write-Host ""
        Write-Host "⚠️  ATENÇÃO: Isso pode demorar!" -ForegroundColor Yellow
        Write-Host ""
        $confirm = Read-Host "Confirma importação de 302 conversas? (S/N)"
        if ($confirm -eq "S" -or $confirm -eq "s") {
            & ".\test-import-conversations-fixed.ps1" -NonInteractive -Choice 2
        } else {
            Write-Host "Cancelado" -ForegroundColor Yellow
        }
    }
    default {
        Write-Host "Opção inválida!" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Para ver diagnóstico detalhado, leia:" -ForegroundColor Yellow
Write-Host "  DIAGNOSTICO_IMPORT_ZERO.md" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

