# Teste DEBUG - Só analisa sem importar
$baseUrl = "http://localhost:8080"

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  DEBUG - ANALISE SEM IMPORTAR" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Usar a mesma conversa de teste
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
    "title": "IAs para Imagens e Vídeos",
    "update_time": 1743390960.0,
    "workspace_id": null
  }
]
'@

Write-Host "Enviando para /chat/debug-import..." -ForegroundColor Yellow
Write-Host ""

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/chat/debug-import" `
        -Method POST `
        -ContentType "application/json; charset=utf-8" `
        -Body $singleConversation `
        -TimeoutSec 30

    Write-Host "RESULTADO:" -ForegroundColor Green
    Write-Host ""
    Write-Host "Total de conversas: $($response.totalConversations)" -ForegroundColor White
    Write-Host ""

    if ($response.conversations) {
        foreach ($conv in $response.conversations) {
            Write-Host "Conversa #$($conv.index):" -ForegroundColor Cyan
            Write-Host "  Título: $($conv.title)" -ForegroundColor White
            Write-Host "  Total mensagens: $($conv.totalMessages)" -ForegroundColor White

            if ($conv.messagesPreview) {
                Write-Host "  Preview das mensagens:" -ForegroundColor Yellow
                foreach ($msg in $conv.messagesPreview) {
                    Write-Host "    [$($msg.role)]: $($msg.content)" -ForegroundColor Gray
                }
            }
            Write-Host ""
        }
    }

} catch {
    Write-Host "ERRO!" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red

    if ($_.ErrorDetails.Message) {
        Write-Host "  Detalhe: $($_.ErrorDetails.Message)" -ForegroundColor Yellow
    }
}

Write-Host ""

