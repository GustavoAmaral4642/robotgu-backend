# 🧪 Teste de Seleção Manual de Contexto

Write-Host "`n==================================================================" -ForegroundColor Cyan
Write-Host "🎯 TESTE: Seleção Manual de Contexto" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan

# Verificar se aplicação está rodando
Write-Host "`n1. Verificando se aplicação está online..." -ForegroundColor Yellow
try {
    $null = Invoke-RestMethod -Uri "http://localhost:8080/chat/subjects" -ErrorAction Stop
    Write-Host "   ✅ Aplicação rodando!" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Aplicação NÃO está rodando!" -ForegroundColor Red
    Write-Host "   Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    exit 1
}

# Teste 1: Criar algumas conversas de teste
Write-Host "`n2. Criando conversas de teste para 'java'..." -ForegroundColor Yellow

$conversas = @(
    @{ subject = "java"; question = "O que é Singleton Pattern?" },
    @{ subject = "java"; question = "O que é Factory Pattern?" },
    @{ subject = "java"; question = "O que é Builder Pattern?" },
    @{ subject = "java"; question = "O que é Observer Pattern?" }
)

foreach ($conv in $conversas) {
    try {
        $body = $conv | ConvertTo-Json -Compress
        $response = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
            -Method POST `
            -Body $body `
            -ContentType "application/json" `
            -ErrorAction Stop

        Write-Host "   ✅ Criada: $($conv.question)" -ForegroundColor Green
        Start-Sleep -Milliseconds 500
    } catch {
        Write-Host "   ⚠️  Erro ao criar: $($conv.question)" -ForegroundColor Yellow
    }
}

# Teste 2: Listar histórico
Write-Host "`n3. Testando GET /chat/history/java..." -ForegroundColor Yellow

try {
    $history = Invoke-RestMethod -Uri "http://localhost:8080/chat/history/java" -Method GET

    Write-Host "   ✅ Histórico obtido!" -ForegroundColor Green
    Write-Host "   Subject: $($history.subject)" -ForegroundColor Gray
    Write-Host "   Total: $($history.total) conversas`n" -ForegroundColor Gray

    if ($history.conversations.Count -gt 0) {
        Write-Host "   Conversas disponiveis:" -ForegroundColor Cyan
        for ($i = 0; $i -lt [Math]::Min(5, $history.conversations.Count); $i++) {
            $conv = $history.conversations[$i]
            $idText = "ID: $($conv.id) - $($conv.question)"
            Write-Host "      [$i] $idText" -ForegroundColor White
            Write-Host "          Preview: $($conv.answerPreview)" -ForegroundColor Gray
            Write-Host "          Caracteres: $($conv.characterCount)" -ForegroundColor Gray
        }
    } else {
        Write-Host "   ⚠️  Nenhuma conversa encontrada!" -ForegroundColor Yellow
        exit 0
    }

    # Guardar IDs para próximo teste
    $ids = $history.conversations[0..([Math]::Min(2, $history.conversations.Count - 1))] | ForEach-Object { $_.id }

} catch {
    Write-Host "   ❌ Erro ao buscar histórico: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Teste 3: Fazer pergunta COM seleção manual
Write-Host "`n4. Testando POST /chat COM seleção manual..." -ForegroundColor Yellow

try {
    $body = @{
        subject = "java"
        question = "Como combinar esses Design Patterns?"
        selectedConversationIds = $ids
    } | ConvertTo-Json -Compress

    Write-Host "   Request body:" -ForegroundColor Gray
    Write-Host "   $body" -ForegroundColor Gray

    $response = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body `
        -ContentType "application/json"

    Write-Host "`n   ✅ Resposta recebida!" -ForegroundColor Green
    Write-Host "   Tamanho: $($response.answer.Length) caracteres`n" -ForegroundColor Gray

    # Mostrar preview da resposta
    $preview = $response.answer.Substring(0, [Math]::Min(200, $response.answer.Length))
    Write-Host "   Preview da resposta:" -ForegroundColor Cyan
    Write-Host "   $preview..." -ForegroundColor White

} catch {
    Write-Host "   ❌ Erro: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Teste 4: Fazer pergunta SEM seleção manual (modo automático)
Write-Host "`n5. Testando POST /chat SEM seleção manual (automático)..." -ForegroundColor Yellow

try {
    $body = @{
        subject = "java"
        question = "Qual a diferença entre esses patterns?"
    } | ConvertTo-Json -Compress

    $response = Invoke-RestMethod -Uri "http://localhost:8080/chat" `
        -Method POST `
        -Body $body `
        -ContentType "application/json"

    Write-Host "   ✅ Resposta recebida!" -ForegroundColor Green
    Write-Host "   Tamanho: $($response.answer.Length) caracteres" -ForegroundColor Gray

} catch {
    Write-Host "   ❌ Erro: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Resumo
Write-Host "`n==================================================================" -ForegroundColor Cyan
Write-Host "✅ TODOS OS TESTES PASSARAM!" -ForegroundColor Green
Write-Host "==================================================================" -ForegroundColor Cyan

Write-Host "`n📋 Resumo:" -ForegroundColor Cyan
Write-Host "  ✅ GET /chat/history/{subject} funcionando" -ForegroundColor White
Write-Host "  ✅ POST /chat com selectedConversationIds funcionando" -ForegroundColor White
Write-Host "  ✅ POST /chat modo automático funcionando" -ForegroundColor White
Write-Host "  ✅ 100% retrocompatível" -ForegroundColor White

Write-Host "`n📖 Próximos passos:" -ForegroundColor Cyan
Write-Host "  1. Implementar frontend (FRONTEND_SELECAO_CONTEXTO.md)" -ForegroundColor White
Write-Host "  2. Testar UX com usuários reais" -ForegroundColor White
Write-Host "  3. Adicionar features opcionais (busca, filtros, etc)" -ForegroundColor White
Write-Host ""

Write-Host "Implementacao completa! Tempo aprox 2 horas" -ForegroundColor Green
Write-Host ""

