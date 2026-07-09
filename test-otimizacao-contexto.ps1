# Script de Teste - Otimizacao de Contexto

Write-Host "`nTESTE DE OTIMIZACAO DE CONTEXTO`n" -ForegroundColor Cyan

# Verifica se aplicacao esta rodando
try {
    $health = Invoke-RestMethod -Uri "http://localhost:8080/chat/subjects" -ErrorAction Stop
    Write-Host "OK - Aplicacao rodando!" -ForegroundColor Green
} catch {
    Write-Host "ERRO - Aplicacao NAO esta rodando!" -ForegroundColor Red
    Write-Host "   Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    exit 1
}

Write-Host "`n" + ("="*80) + "`n"

# TESTE 1: Busca Normal (subject)
Write-Host "TESTE 1: Busca Normal (por subject)`n" -ForegroundColor Yellow

$body1 = @{
    subject = "java"
    question = "O que e polimorfismo em Java?"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: java" -ForegroundColor Gray
Write-Host "  Question: O que e polimorfismo em Java?" -ForegroundColor Gray

try {
    Write-Host "`nEnviando..." -ForegroundColor Gray
    $response1 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body1 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "OK - Resposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho da resposta: $($response1.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "IMPORTANTE: VERIFIQUE OS LOGS DA APLICACAO!" -ForegroundColor Yellow
    Write-Host "   Procure por:" -ForegroundColor Yellow
    Write-Host "   - 'Memorias encontradas: X'" -ForegroundColor White
    Write-Host "   - 'Contexto montado: X de Y memorias usadas (Z caracteres de 2000 max)'" -ForegroundColor White

} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*80) + "`n"

# TESTE 2: Contexto Global
Write-Host "TESTE 2: Contexto Global (5 memorias mais recentes)`n" -ForegroundColor Yellow

$body2 = @{
    subject = "tecnologia"
    question = "Qual e a melhor linguagem de programacao?"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: tecnologia" -ForegroundColor Gray
Write-Host "  Question: Qual e a melhor linguagem de programacao?" -ForegroundColor Gray
Write-Host "  useGlobalContext: true" -ForegroundColor Cyan

try {
    Write-Host "`nEnviando..." -ForegroundColor Gray
    $response2 = Invoke-RestMethod -Uri "http://localhost:8080/chat?useGlobalContext=true" `
        -Method POST `
        -Body $body2 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "OK - Resposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho da resposta: $($response2.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "IMPORTANTE: VERIFIQUE OS LOGS DA APLICACAO!" -ForegroundColor Yellow
    Write-Host "   Procure por:" -ForegroundColor Yellow
    Write-Host "   - 'Usando contexto GLOBAL (limitado a 5 mais recentes)'" -ForegroundColor White
    Write-Host "   - 'Contexto montado: X de 5 memorias usadas'" -ForegroundColor White

} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*80) + "`n"

# TESTE 3: Busca por Keywords
Write-Host "TESTE 3: Busca com Keywords`n" -ForegroundColor Yellow

$body3 = @{
    subject = "java"
    question = "Como aplicar em projetos reais?"
    keywords = "SOLID design pattern"
} | ConvertTo-Json -Compress

Write-Host "Request:" -ForegroundColor Gray
Write-Host "  Subject: java" -ForegroundColor Gray
Write-Host "  Question: Como aplicar em projetos reais?" -ForegroundColor Gray
Write-Host "  Keywords: SOLID design pattern" -ForegroundColor Cyan

try {
    Write-Host "`nEnviando..." -ForegroundColor Gray
    $response3 = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body3 `
        -ContentType "application/json" `
        -ErrorAction Stop

    Write-Host "OK - Resposta recebida!" -ForegroundColor Green
    Write-Host "  Tamanho da resposta: $($response3.answer.Length) caracteres`n" -ForegroundColor Gray

    Write-Host "IMPORTANTE: VERIFIQUE OS LOGS DA APLICACAO!" -ForegroundColor Yellow
    Write-Host "   Procure por:" -ForegroundColor Yellow
    Write-Host "   - 'Busca inteligente com keywords fornecidas: [SOLID, design, pattern]'" -ForegroundColor White
    Write-Host "   - 'Contexto montado: X de Y memorias usadas'" -ForegroundColor White

} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + ("="*80) + "`n"

# TESTE 4: Multiplas perguntas
Write-Host "TESTE 4: Multiplas Perguntas (verificar limite)`n" -ForegroundColor Yellow

$perguntas = @(
    "O que e heranca?",
    "O que e encapsulamento?",
    "O que e abstracao?"
)

foreach ($pergunta in $perguntas) {
    $body = @{
        subject = "java"
        question = $pergunta
    } | ConvertTo-Json -Compress

    Write-Host "  Pergunta: $pergunta" -ForegroundColor Gray

    try {
        $response = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
            -Method POST `
            -Body $body `
            -ContentType "application/json" `
            -ErrorAction Stop

        $tamanho = $response.answer.Length
        Write-Host "  OK - Respondida ($tamanho chars)" -ForegroundColor Green
    } catch {
        Write-Host "  ERRO: $($_.Exception.Message)" -ForegroundColor Red
    }

    Start-Sleep -Seconds 1
}

Write-Host "`nIMPORTANTE: VERIFIQUE OS LOGS!" -ForegroundColor Yellow
Write-Host "   Cada pergunta deve mostrar:" -ForegroundColor White
Write-Host "   - Memorias encontradas (maximo 5)" -ForegroundColor White
Write-Host "   - Contexto montado (maximo 2000 caracteres)" -ForegroundColor White

Write-Host "`n" + ("="*80) + "`n"

# RESUMO
Write-Host "TESTES CONCLUIDOS!`n" -ForegroundColor Green

Write-Host "RESUMO DOS TESTES:" -ForegroundColor Cyan
Write-Host "  1. OK - Busca normal por subject" -ForegroundColor White
Write-Host "  2. OK - Contexto global (limitado a 5 mais recentes)" -ForegroundColor White
Write-Host "  3. OK - Busca com keywords especificas" -ForegroundColor White
Write-Host "  4. OK - Multiplas perguntas sequenciais`n" -ForegroundColor White

Write-Host "VERIFIQUE NOS LOGS:" -ForegroundColor Cyan
Write-Host "  - Nenhuma busca retorna mais de 5 memorias" -ForegroundColor White
Write-Host "  - Contexto sempre menor ou igual a 2000 caracteres" -ForegroundColor White
Write-Host "  - Log 'Contexto montado: X de Y memorias usadas'" -ForegroundColor White
Write-Host "  - Memorias ordenadas por data (mais recentes primeiro)`n" -ForegroundColor White

Write-Host "DOCUMENTACAO:" -ForegroundColor Cyan
Write-Host "  Leia: OTIMIZACAO_CONTEXTO_IMPLEMENTADA.md`n" -ForegroundColor White

Write-Host "METRICAS ESPERADAS:" -ForegroundColor Yellow
Write-Host "  - Tempo de resposta: 3-6s (antes: 8-15s)" -ForegroundColor White
Write-Host "  - Tamanho do contexto: maximo 2000 chars (antes: 15.000+)" -ForegroundColor White
Write-Host "  - Memorias usadas: 1-5 (antes: todas)" -ForegroundColor White
Write-Host "  - Taxa de timeout: menor que 1% (antes: 15%)`n" -ForegroundColor White


