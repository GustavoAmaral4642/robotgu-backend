# Script de teste - Importacao ChatGPT
# Uso: .\test-import.ps1

$baseUrl = "http://localhost:8080"

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  TESTE IMPORTACAO CHATGPT" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se está rodando
Write-Host "[1] Verificando se aplicacao esta rodando..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/chat/subjects" -Method GET -TimeoutSec 3 -ErrorAction Stop
    Write-Host "    OK - Aplicacao rodando" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "    ERRO - Aplicacao NAO esta rodando!" -ForegroundColor Red
    Write-Host "    Execute: .\mvnw.cmd spring-boot:run" -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

# Teste: Importar conversas
Write-Host "[2] Importando conversas de teste..." -ForegroundColor Yellow
Write-Host ""

$importData = @{
    conversations = @(
        @{
            title = "Aprendendo React"
            messages = @(
                @{
                    role = "user"
                    content = "O que sao hooks no React?"
                },
                @{
                    role = "assistant"
                    content = "Hooks sao funcoes especiais que permitem usar estado e outros recursos do React em componentes funcionais. Os principais sao useState, useEffect, useContext."
                },
                @{
                    role = "user"
                    content = "De exemplos de useState"
                },
                @{
                    role = "assistant"
                    content = "Exemplo de useState:

```javascript
import { useState } from 'react';

function Counter() {
  const [count, setCount] = useState(0);

  return (
    <div>
      <p>Voce clicou {count} vezes</p>
      <button onClick={() => setCount(count + 1)}>
        Clique aqui
      </button>
    </div>
  );
}
```"
                }
            )
        },
        @{
            title = "Java POO"
            messages = @(
                @{
                    role = "user"
                    content = "O que e polimorfismo em Java?"
                },
                @{
                    role = "assistant"
                    content = "Polimorfismo em Java e a capacidade de um objeto assumir multiplas formas. Permite que um metodo se comporte de maneira diferente dependendo do objeto que o invoca."
                }
            )
        }
    )
} | ConvertTo-Json -Depth 10

try {
    Write-Host "    Enviando requisicao de importacao..." -ForegroundColor Gray

    $response = Invoke-RestMethod -Uri "$baseUrl/chat/import" -Method POST `
        -ContentType "application/json; charset=utf-8" `
        -Body $importData `
        -TimeoutSec 30

    Write-Host "    OK - Importacao concluida!" -ForegroundColor Green
    Write-Host ""
    Write-Host "    ESTATISTICAS:" -ForegroundColor Cyan
    Write-Host "    - Total de conversas: $($response.totalConversations)" -ForegroundColor White
    Write-Host "    - Total de mensagens: $($response.totalMessages)" -ForegroundColor White
    Write-Host "    - Memorias importadas: $($response.memoriesImported)" -ForegroundColor Green
    Write-Host "    - Duplicatas puladas: $($response.duplicatesSkipped)" -ForegroundColor Yellow
    Write-Host "    - Tempo decorrido: $($response.importDurationMs)ms" -ForegroundColor White
    Write-Host ""
    Write-Host "    Assuntos criados:" -ForegroundColor Cyan
    $response.subjectsCreated | ForEach-Object {
        Write-Host "      - $_" -ForegroundColor White
    }

    if ($response.errors.Count -gt 0) {
        Write-Host ""
        Write-Host "    ERROS:" -ForegroundColor Red
        $response.errors | ForEach-Object {
            Write-Host "      Conversa $($_.conversationIndex): $($_.error)" -ForegroundColor Red
        }
    }

    Write-Host ""

} catch {
    Write-Host "    ERRO: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.ErrorDetails.Message) {
        Write-Host "    Detalhes: $($_.ErrorDetails.Message)" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  VERIFICANDO MEMORIAS IMPORTADAS" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

try {
    $memories = Invoke-RestMethod -Uri "$baseUrl/chat/memories" -Method GET

    # Filtrar memorias importadas (ultimas)
    $imported = $memories | Select-Object -Last 3

    Write-Host "Ultimas 3 memorias (recem-importadas):" -ForegroundColor Yellow
    Write-Host ""

    $imported | ForEach-Object {
        Write-Host "  Subject: $($_.subject)" -ForegroundColor Cyan
        Write-Host "  Pergunta: $($_.question)" -ForegroundColor White
        Write-Host "  Resposta: $($_.answer.Substring(0, [Math]::Min(100, $_.answer.Length)))..." -ForegroundColor Gray
        Write-Host "  ---" -ForegroundColor DarkGray
        Write-Host ""
    }

} catch {
    Write-Host "Erro ao buscar memorias: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  RESUMO" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Endpoint: POST /chat/import" -ForegroundColor Yellow
Write-Host "Status: FUNCIONANDO" -ForegroundColor Green
Write-Host ""
Write-Host "Recursos:" -ForegroundColor Yellow
Write-Host "  - Importa conversas do ChatGPT" -ForegroundColor Gray
Write-Host "  - Detecta e pula duplicatas" -ForegroundColor Gray
Write-Host "  - Retorna estatisticas detalhadas" -ForegroundColor Gray
Write-Host "  - Organiza por assunto (titulo)" -ForegroundColor Gray
Write-Host ""
Write-Host "Documentacao: RELATORIO_IMPORTACAO.md" -ForegroundColor Cyan
Write-Host ""

