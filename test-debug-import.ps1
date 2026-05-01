# Script de DEBUG - Importação de 1 conversa
# Uso: .\test-debug-import.ps1

$baseUrl = "http://localhost:8080"

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  DEBUG - IMPORTAÇÃO 1 CONVERSA" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Criar JSON com apenas a PRIMEIRA conversa do arquivo real
# (copiado das primeiras 50 linhas que vimos)
$singleConversation = @'
[
  {
    "async_status": null,
    "atlas_mode_enabled": null,
    "context_scopes": null,
    "conversation_id": "67ea07c2-5d9c-800c-a80b-3531f298b7a6",
    "conversation_origin": null,
    "conversation_template_id": null,
    "create_time": 1743390658.485961,
    "current_node": "663f1adf-141e-4c79-9aa3-7be4c893412a",
    "default_model_slug": "auto",
    "disabled_tool_ids": [],
    "gizmo_type": null,
    "id": "67ea07c2-5d9c-800c-a80b-3531f298b7a6",
    "is_archived": false,
    "is_do_not_remember": null,
    "is_starred": null,
    "mapping": {
      "215daad0-8e8e-4774-bcdc-1521dc3ee6cb": {
        "children": [
          "7c55afb6-1b5b-4d99-91c1-404d4c51fceb"
        ],
        "id": "215daad0-8e8e-4774-bcdc-1521dc3ee6cb",
        "message": {
          "author": {
            "metadata": {},
            "name": null,
            "role": "user"
          },
          "channel": null,
          "content": {
            "content_type": "text",
            "parts": [
              "Qual ia é especializada em criar imagens e vídeos? Grátis?"
            ]
          },
          "create_time": 1743390658.194,
          "end_turn": null,
          "id": "215daad0-8e8e-4774-bcdc-1521dc3ee6cb",
          "metadata": {
            "can_save": false,
            "dictation": false,
            "message_source": null,
            "message_type": null,
            "request_id": "928ca81def09f199-DFW",
            "serialization_metadata": {
              "custom_symbol_offsets": []
            },
            "timestamp_": "absolute"
          }
        }
      },
      "7c55afb6-1b5b-4d99-91c1-404d4c51fceb": {
        "children": [],
        "id": "7c55afb6-1b5b-4d99-91c1-404d4c51fceb",
        "message": {
          "author": {
            "metadata": {},
            "name": "ChatGPT",
            "role": "assistant"
          },
          "channel": null,
          "content": {
            "content_type": "text",
            "parts": [
              "Existem várias IAs gratuitas especializadas em criar imagens e vídeos..."
            ]
          },
          "create_time": 1743390659.5,
          "end_turn": true,
          "id": "7c55afb6-1b5b-4d99-91c1-404d4c51fceb",
          "metadata": {
            "citations": [],
            "finish_details": {
              "stop_tokens": [],
              "type": "stop"
            }
          }
        }
      }
    },
    "moderation_results": [],
    "name": null,
    "plugin_ids": null,
    "safe_urls": [],
    "title": "Teste Debug Import Nova Conversa Unica 2026-04-28",
    "update_time": 1743390960.0,
    "workspace_id": null
  }
]
'@

Write-Host "Enviando para API..." -ForegroundColor Yellow
Write-Host ""

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/chat/import" `
        -Method POST `
        -ContentType "application/json; charset=utf-8" `
        -Body $singleConversation `
        -TimeoutSec 30

    Write-Host "SUCESSO!" -ForegroundColor Green
    Write-Host "  - Memorias importadas: $($response.memoriesImported)" -ForegroundColor White
    Write-Host "  - Duplicadas puladas: $($response.duplicatesSkipped)" -ForegroundColor White
    Write-Host "  - Erros: $($response.errors)" -ForegroundColor White

} catch {
    Write-Host "ERRO!" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red

    if ($_.ErrorDetails.Message) {
        Write-Host "  Detalhe: $($_.ErrorDetails.Message)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Verifique os LOGS da aplicação para ver os detalhes do processamento" -ForegroundColor Cyan
Write-Host ""

