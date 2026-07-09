# 🚀 RESUMO EXECUTIVO: Seleção Manual de Contexto

**Para:** Time de Frontend  
**De:** Backend Team  
**Data:** 2026-07-09  
**Urgência:** 📌 Pronto para implementação

---

## ⚡ TL;DR (Muito Resumido)

Foi adicionada a funcionalidade de **seleção manual de contexto**:

1. **Novo endpoint:** `GET /chat/history/{subject}` → Lista conversas disponíveis
2. **Campo novo no POST /chat:** `selectedConversationIds` (opcional, array de IDs)
3. **100% retrocompatível** → Não quebra nada existente

---

## 📋 O QUE PRECISA SER FEITO NO FRONTEND

### 1. Adicionar Toggle de Modo
```
[🤖 Automático] [👤 Manual]
```

### 2. Se modo = Manual → Mostrar lista de conversas
- Chamar: `GET /chat/history/{subject}`
- Exibir com checkboxes para seleção
- Mostrar: pergunta, preview, data, tamanho

### 3. Ao enviar pergunta → Incluir IDs selecionados (se modo manual)
```javascript
{
  "subject": "java",
  "question": "Como usar?",
  "selectedConversationIds": [23, 45, 67]  // ← Adicionar isso
}
```

---

## 🔌 ENDPOINTS

### GET /chat/history/{subject} (NOVO)

**Request:**
```
GET http://localhost:8080/chat/history/java
```

**Response:**
```json
{
  "subject": "java",
  "total": 15,
  "conversations": [
    {
      "id": 23,
      "question": "O que é Singleton Pattern?",
      "answerPreview": "Singleton é um design pattern...",
      "createdAt": "2026-01-15T10:30:00",
      "characterCount": 450
    }
  ]
}
```

### POST /chat (ATUALIZADO)

**Request (MODO MANUAL):**
```json
{
  "subject": "java",
  "question": "Como combinar?",
  "selectedConversationIds": [23, 45]  // ← NOVO (opcional)
}
```

**Request (MODO AUTO - não mudou):**
```json
{
  "subject": "java",
  "question": "Como usar?"
}
```

---

## 💻 CÓDIGO EXEMPLO (Copy & Paste)

### Carregar Conversas
```javascript
async function loadConversations(subject) {
  const response = await fetch(`/chat/history/${subject}`);
  const { conversations } = await response.json();
  return conversations;
}
```

### Enviar com Seleção Manual
```javascript
async function sendQuestion(subject, question, selectedIds = null) {
  const body = { subject, question };
  
  // Se tem IDs selecionados, adiciona no body
  if (selectedIds && selectedIds.length > 0) {
    body.selectedConversationIds = selectedIds;
  }
  
  const response = await fetch('/chat', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body)
  });
  
  return response.json();
}
```

---

## 🎨 UI SUGERIDA

```
┌─────────────────────────────────────────┐
│ Modo de Contexto:                       │
│ [●Automático] [○Manual]                 │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐ (Se modo = Manual)
│ Selecione conversas como contexto:      │
│                                          │
│ ☑ [#23] O que é Singleton Pattern?     │
│   Preview: Singleton é um design...     │
│   15/01/2026 | 450 chars                │
│                                          │
│ ☑ [#45] Como usar Builder Pattern?     │
│   Preview: Builder Pattern permite...   │
│   14/01/2026 | 532 chars                │
│                                          │
│ ☐ [#67] Diferença entre Abstract...    │
│   Preview: Abstract Factory cria...     │
│   13/01/2026 | 678 chars                │
│                                          │
│ Total selecionado: 2 conversas (982 chars)│
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│ Sua pergunta:                            │
│ [________________________]               │
│                                          │
│ [Enviar]                                 │
└─────────────────────────────────────────┘
```

---

## ✅ CHECKLIST RÁPIDO

**Mínimo Viável (1-2h):**
- [ ] Toggle Auto/Manual
- [ ] Chamar GET /chat/history quando modo = manual
- [ ] Lista com checkboxes
- [ ] Enviar selectedConversationIds no POST

**Melhorias (3-5h total):**
- [ ] Contador de caracteres
- [ ] Busca na lista
- [ ] Loading states
- [ ] Validações

---

## 🧪 COMO TESTAR

### 1. Testar endpoint de histórico:
```bash
curl http://localhost:8080/chat/history/java
```

### 2. Enviar com seleção manual:
```bash
curl -X POST http://localhost:8080/chat \
  -H "Content-Type: application/json" \
  -d '{
    "subject": "java",
    "question": "Como combinar?",
    "selectedConversationIds": [23, 45]
  }'
```

### 3. Enviar em modo auto (retrocompatibilidade):
```bash
curl -X POST http://localhost:8080/chat \
  -H "Content-Type: application/json" \
  -d '{
    "subject": "java",
    "question": "Como usar?"
  }'
```

---

## ⚠️ PONTOS DE ATENÇÃO

1. **Campo opcional:** Se `selectedConversationIds` não for enviado, usa busca automática (como antes)
2. **Array vazio:** Se enviar `[]`, backend ignora e usa busca automática
3. **IDs inválidos:** Backend usa apenas os IDs que encontrar (não dá erro)
4. **Limite de contexto:** Backend pode truncar se selecionar muitas conversas (recomenda-se mostrar alerta)

---

## 📞 CONTATO

**Dúvidas?**
- Documentação completa: `API_SELECAO_MANUAL_FRONTEND.md`
- Implementação backend: `IMPLEMENTACAO_SELECAO_MANUAL.md`
- Testar: `test-selecao-manual-contexto.ps1`

**Status:** 🟢 Backend 100% pronto  
**Aguardando:** Frontend implementation  
**Prazo estimado:** 3-5 horas

---

## 🎯 PRIORIDADE DE IMPLEMENTAÇÃO

### Fase 1 (Esta Sprint): ⭐⭐⭐
- Toggle de modo
- Lista básica de conversas
- Enviar IDs selecionados

### Fase 2 (Próxima Sprint):
- Melhorias de UX
- Filtros e buscas
- Otimizações

---

**Backend Ready**: ✅  
**API Documented**: ✅  
**Waiting for**: Frontend 👨‍💻

