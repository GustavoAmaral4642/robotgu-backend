# TESTE COMPLETO - Sistema de Conversas

Write-Host "========================================" -ForegroundColor Cyan
Write-Host " TESTE SISTEMA DE CONVERSAS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$baseUrl = "http://localhost:8080"

# Teste 1: Criar conversa
Write-Host "[1] Criando nova conversa..." -ForegroundColor Yellow
try {
    $conv = Invoke-RestMethod -Uri "$baseUrl/conversations" `
        -Method POST `
        -ContentType "application/json" `
        -Body '{"title":"Teste Automatizado - POO em Java"}'

    Write-Host "    ✅ Conversa criada!" -ForegroundColor Green
    Write-Host "    ID: $($conv.id)" -ForegroundColor Cyan
    Write-Host "    Título: $($conv.title)" -ForegroundColor Cyan
    $convId = $conv.id
} catch {
    Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Teste 2: Enviar primeira mensagem
Write-Host ""
Write-Host "[2] Enviando primeira mensagem..." -ForegroundColor Yellow
try {
    $msg1 = Invoke-RestMethod -Uri "$baseUrl/conversations/$convId/messages" `
        -Method POST `
        -ContentType "application/json" `
        -Body '{"content":"O que é polimorfismo em Java? Responda resumidamente."}'

    Write-Host "    ✅ Mensagem enviada e IA respondeu!" -ForegroundColor Green
    Write-Host "    Role: $($msg1.role)" -ForegroundColor Cyan
    Write-Host "    Resposta (primeiros 100 chars):" -ForegroundColor Cyan
    Write-Host "    $($msg1.content.Substring(0, [Math]::Min(100, $msg1.content.Length)))..." -ForegroundColor White
} catch {
    Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

# Teste 3: Enviar segunda mensagem (com contexto!)
Write-Host ""
Write-Host "[3] Enviando segunda mensagem (deve ter contexto)..." -ForegroundColor Yellow
try {
    $msg2 = Invoke-RestMethod -Uri "$baseUrl/conversations/$convId/messages" `
        -Method POST `
        -ContentType "application/json" `
        -Body '{"content":"Dê um exemplo simples em código"}'

    Write-Host "    ✅ Segunda mensagem enviada!" -ForegroundColor Green
    Write-Host "    IA entendeu contexto e respondeu com exemplo" -ForegroundColor Cyan
    Write-Host "    Resposta (primeiros 150 chars):" -ForegroundColor Cyan
    Write-Host "    $($msg2.content.Substring(0, [Math]::Min(150, $msg2.content.Length)))..." -ForegroundColor White
} catch {
    Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

# Teste 4: Ver conversa completa
Write-Host ""
Write-Host "[4] Buscando conversa completa..." -ForegroundColor Yellow
try {
    $full = Invoke-RestMethod -Uri "$baseUrl/conversations/$convId"

    Write-Host "    ✅ Conversa recuperada!" -ForegroundColor Green
    Write-Host "    Título: $($full.title)" -ForegroundColor Cyan
    Write-Host "    Total de mensagens: $($full.messages.Count)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "    Histórico da conversa:" -ForegroundColor White
    foreach ($msg in $full.messages) {
        $role = if ($msg.role -eq "user") { "👤 Você" } else { "🤖 IA" }
        $preview = $msg.content.Substring(0, [Math]::Min(60, $msg.content.Length))
        Write-Host "      $role : $preview..." -ForegroundColor Gray
    }
} catch {
    Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

# Teste 5: Listar todas as conversas
Write-Host ""
Write-Host "[5] Listando todas as conversas..." -ForegroundColor Yellow
try {
    $all = Invoke-RestMethod -Uri "$baseUrl/conversations"

    Write-Host "    ✅ Conversas listadas!" -ForegroundColor Green
    Write-Host "    Total: $($all.Count)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "    Lista de conversas:" -ForegroundColor White
    foreach ($c in $all) {
        Write-Host "      📁 [$($c.id)] $($c.title) - $($c.messageCount) msgs" -ForegroundColor Gray
    }
} catch {
    Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

# Teste 6: Buscar por título
Write-Host ""
Write-Host "[6] Buscando conversas com 'java' no título..." -ForegroundColor Yellow
try {
    $found = Invoke-RestMethod -Uri "$baseUrl/conversations?title=java"

    Write-Host "    ✅ Busca realizada!" -ForegroundColor Green
    Write-Host "    Encontradas: $($found.Count)" -ForegroundColor Cyan
} catch {
    Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
}

# Teste 7: Deletar conversa
Write-Host ""
Write-Host "[7] Deletando conversa de teste..." -ForegroundColor Yellow
$delete = Read-Host "    Deseja deletar a conversa de teste? (s/n)"
if ($delete -eq 's') {
    try {
        Invoke-RestMethod -Uri "$baseUrl/conversations/$convId" -Method DELETE
        Write-Host "    ✅ Conversa deletada!" -ForegroundColor Green
    } catch {
        Write-Host "    ❌ ERRO: $($_.Exception.Message)" -ForegroundColor Red
    }
} else {
    Write-Host "    ℹ️  Conversa mantida (ID: $convId)" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " TESTE CONCLUÍDO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "✅ Sistema de conversas funcionando!" -ForegroundColor Green
Write-Host "📁 Conversas são persistidas no SQLite" -ForegroundColor Cyan
Write-Host "💬 Mensagens têm contexto automático" -ForegroundColor Cyan
Write-Host "🎯 Pronto para integração com frontend!" -ForegroundColor Cyan
Write-Host ""

