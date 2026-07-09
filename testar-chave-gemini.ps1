# Script para testar chave do Gemini ANTES de usar no projeto

Write-Host "`nTESTE DE CHAVE GEMINI`n" -ForegroundColor Cyan

# Solicita a chave
$key = Read-Host "Cole sua chave do Gemini (comeca com AIza...)"

if ($key -eq "" -or $key.Length -lt 30) {
    Write-Host "ERRO: Chave invalida ou muito curta!" -ForegroundColor Red
    exit 1
}

Write-Host "`nTestando chave na API do Gemini..." -ForegroundColor Yellow

# Monta o body
$body = @{
    contents = @(
        @{
            parts = @(
                @{
                    text = "Responda apenas: OK"
                }
            )
        }
    )
} | ConvertTo-Json -Depth 10

$uri = "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=$key"

try {
    $response = Invoke-RestMethod -Uri $uri -Method POST -Body $body -ContentType "application/json" -ErrorAction Stop

    Write-Host "`nSUCESSO! Chave valida!" -ForegroundColor Green
    Write-Host "Resposta da IA: $($response.candidates[0].content.parts[0].text)" -ForegroundColor White

    Write-Host "`nProximo passo:" -ForegroundColor Cyan
    Write-Host "1. Copie esta chave" -ForegroundColor White
    Write-Host "2. Cole em: src/main/resources/application.properties" -ForegroundColor White
    Write-Host "3. Linha: gemini.api.key=SUA_CHAVE" -ForegroundColor White

    Write-Host "`nChave testada:" -ForegroundColor Gray
    Write-Host $key -ForegroundColor DarkGray

} catch {
    $statusCode = $_.Exception.Response.StatusCode.value__

    Write-Host "`nERRO: Chave invalida!" -ForegroundColor Red

    if ($statusCode -eq 403) {
        Write-Host "Codigo: 403 - Chave nao autorizada" -ForegroundColor Yellow
        Write-Host "`nSolucao:" -ForegroundColor Cyan
        Write-Host "1. Acesse: https://aistudio.google.com/apikey" -ForegroundColor White
        Write-Host "2. Gere uma NOVA chave" -ForegroundColor White
        Write-Host "3. Execute este script novamente" -ForegroundColor White
    }
    elseif ($statusCode -eq 429) {
        Write-Host "Codigo: 429 - Quota excedida" -ForegroundColor Yellow
        Write-Host "`nSolucao:" -ForegroundColor Cyan
        Write-Host "1. Aguarde ate amanha (quota reseta 00:00 UTC)" -ForegroundColor White
        Write-Host "2. OU gere chave em outro projeto Google" -ForegroundColor White
    }
    else {
        Write-Host "Codigo: $statusCode" -ForegroundColor Yellow
        Write-Host "Mensagem: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host ""

