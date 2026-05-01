$body = '{"subject":"java","question":"O que e uma interface em Java?"}'

try {
    $r = Invoke-WebRequest `
        -Uri "http://localhost:8080/chat" `
        -Method POST `
        -ContentType "application/json" `
        -Body $body `
        -TimeoutSec 60 `
        -ErrorAction Stop

    Write-Host "=== SUCESSO ===" -ForegroundColor Green
    Write-Host "HTTP Status: $($r.StatusCode)"
    Write-Host "Resposta:"
    $r.Content
}
catch {
    Write-Host "=== ERRO ===" -ForegroundColor Red
    Write-Host "HTTP Status: $($_.Exception.Response.StatusCode.value__)"
    $stream = $_.Exception.Response.GetResponseStream()
    $reader = [System.IO.StreamReader]::new($stream)
    $errBody = $reader.ReadToEnd()
    Write-Host "Body do erro:"
    Write-Host $errBody
}

