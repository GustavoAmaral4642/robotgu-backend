# Script de teste - Importação Multi-Formato ChatGPT (CORRIGIDO)
# Uso: .\test-import-conversations-fixed.ps1

$baseUrl = "http://localhost:8080"
$exportDir = "D:\Desenvolvimento\Projetos\Freelancer\RobotGu\RobotGu\f195558ec5e4dc39b4997eb5aef405387553e4e39d38fea654c8042e758518cd-2026-04-27-11-31-13-369d49c3e6374eeca233cfb375500307"

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  TESTE IMPORTACAO MULTI-FORMATO" -ForegroundColor Cyan
Write-Host "  (VERSAO CORRIGIDA)" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se está rodando
Write-Host "[1] Verificando se aplicacao esta rodando..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/chat/subjects" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
    Write-Host "    OK - Aplicacao rodando" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "    ERRO - Aplicacao NAO esta rodando!" -ForegroundColor Red
    Write-Host "    Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

# Função para testar importação
function Test-Import {
    param(
        [string]$FilePath,
        [string]$FileName
    )

    Write-Host ""
    Write-Host "-----------------------------------" -ForegroundColor Cyan
    Write-Host "Testando: $FileName" -ForegroundColor Cyan
    Write-Host "-----------------------------------" -ForegroundColor Cyan

    if (!(Test-Path $FilePath)) {
        Write-Host "  ERRO: Arquivo nao encontrado!" -ForegroundColor Red
        return
    }

    $fileInfo = Get-Item $FilePath
    Write-Host "  Tamanho: $($fileInfo.Length) bytes" -ForegroundColor Gray

    # Análise prévia do JSON
    try {
        $json = Get-Content $FilePath -Raw
        $data = $json | ConvertFrom-Json

        if ($data -is [array]) {
            Write-Host "  Formato: Array com $($data.Count) elementos" -ForegroundColor Gray

            if ($data.Count -gt 0) {
                $first = $data[0]
                Write-Host "  Primeira conversa:" -ForegroundColor Gray
                Write-Host "    - Tem 'mapping'? $($first.mapping -ne $null)" -ForegroundColor Gray
                Write-Host "    - Tem 'messages'? $($first.messages -ne $null)" -ForegroundColor Gray
                Write-Host "    - Titulo: $($first.title)" -ForegroundColor Gray
            }
        } else {
            Write-Host "  Formato: Objeto unico" -ForegroundColor Gray
            Write-Host "    - Tem 'conversations'? $($data.conversations -ne $null)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "  AVISO: Nao foi possivel analisar JSON (arquivo muito grande?)" -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "  Enviando para API..." -ForegroundColor Yellow

    try {
        $body = Get-Content $FilePath -Raw

        $response = Invoke-RestMethod -Uri "$baseUrl/chat/import" `
            -Method POST `
            -ContentType "application/json; charset=utf-8" `
            -Body $body `
            -TimeoutSec 60

        Write-Host ""
        Write-Host "  SUCESSO!" -ForegroundColor Green
        Write-Host "  Resultado:" -ForegroundColor Green
        Write-Host "    - Memorias importadas: $($response.memoriesImported)" -ForegroundColor White
        Write-Host "    - Duplicadas puladas: $($response.duplicatesSkipped)" -ForegroundColor White
        Write-Host "    - Erros: $($response.errors)" -ForegroundColor White
        Write-Host "    - Tempo: $($response.timeMs)ms" -ForegroundColor White

        return $true

    } catch {
        Write-Host ""
        Write-Host "  ERRO na API!" -ForegroundColor Red

        $errorDetail = $_.ErrorDetails.Message
        if ($errorDetail) {
            try {
                $errorJson = $errorDetail | ConvertFrom-Json
                Write-Host "    Erro: $($errorJson.error)" -ForegroundColor Red
                if ($errorJson.hint) {
                    Write-Host "    Dica: $($errorJson.hint)" -ForegroundColor Yellow
                }
            } catch {
                Write-Host "    $errorDetail" -ForegroundColor Red
            }
        } else {
            Write-Host "    $($_.Exception.Message)" -ForegroundColor Red
        }

        return $false
    }
}

# Menu de opções
Write-Host "Escolha qual arquivo testar:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1 - shared_conversations.json (pequeno, 3 conversas)" -ForegroundColor White
Write-Host "2 - conversations.json (grande, 79 conversas)" -ForegroundColor White
Write-Host "3 - Testar ambos" -ForegroundColor White
Write-Host "4 - Arquivo customizado (você informa o caminho)" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Digite sua escolha (1-4)"

switch ($choice) {
    "1" {
        Test-Import -FilePath "$exportDir\shared_conversations.json" -FileName "shared_conversations.json"
    }
    "2" {
        Test-Import -FilePath "$exportDir\conversations.json" -FileName "conversations.json"
    }
    "3" {
        Write-Host ""
        Write-Host "Testando arquivo pequeno primeiro..." -ForegroundColor Yellow
        $success1 = Test-Import -FilePath "$exportDir\shared_conversations.json" -FileName "shared_conversations.json"

        if ($success1) {
            Write-Host ""
            Write-Host "Agora testando arquivo grande..." -ForegroundColor Yellow
            Start-Sleep -Seconds 2
            Test-Import -FilePath "$exportDir\conversations.json" -FileName "conversations.json"
        } else {
            Write-Host ""
            Write-Host "AVISO: Primeiro teste falhou. Corrija antes de testar o arquivo grande." -ForegroundColor Yellow
        }
    }
    "4" {
        $customPath = Read-Host "Digite o caminho completo do arquivo"
        if (Test-Path $customPath) {
            $fileName = Split-Path -Leaf $customPath
            Test-Import -FilePath $customPath -FileName $fileName
        } else {
            Write-Host "  ERRO: Arquivo nao encontrado!" -ForegroundColor Red
        }
    }
    default {
        Write-Host "Opcao invalida!" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  TESTE CONCLUIDO" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

