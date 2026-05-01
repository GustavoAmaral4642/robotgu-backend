# 📚 FORMATOS SUPORTADOS - Importação ChatGPT

## 🎯 VISÃO GERAL

O sistema agora suporta **4 formatos diferentes** de export do ChatGPT.

---

## ✅ FORMATO 1: Export Completo (conversations.json)

**Características:**
- Campo `mapping` com estrutura complexa
- Timestamps precisos
- Metadados completos

**Exemplo:**
```json
[
  {
    "id": "conv-123",
    "title": "Aprendendo React",
    "create_time": 1698765432.123,
    "mapping": {
      "node-abc": {
        "id": "node-abc",
        "message": {
          "id": "msg-1",
          "author": {
            "role": "user"
          },
          "create_time": 1698765432.123,
          "content": {
            "content_type": "text",
            "parts": ["O que são hooks no React?"]
          }
        }
      },
      "node-def": {
        "id": "node-def",
        "parent": "node-abc",
        "message": {
          "id": "msg-2",
          "author": {
            "role": "assistant"
          },
          "create_time": 1698765440.456,
          "content": {
            "content_type": "text",
            "parts": ["Hooks são funções especiais do React..."]
          }
        }
      }
    }
  }
]
```

**Como o sistema processa:**
1. Detecta campo `mapping`
2. Itera sobre os nós
3. Extrai mensagens com `author.role` = "user" ou "assistant"
4. Ordena por `create_time`
5. Converte para formato interno

---

## ✅ FORMATO 2: Simplificado com `messages`

**Características:**
- Array direto de mensagens
- Mais simples e legível
- Sem metadados complexos

**Exemplo:**
```json
[
  {
    "title": "Aprendendo React",
    "messages": [
      {
        "role": "user",
        "content": "O que são hooks no React?"
      },
      {
        "role": "assistant",
        "content": "Hooks são funções especiais do React que permitem usar state e outros recursos sem escrever classes."
      },
      {
        "role": "user",
        "content": "Quais são os hooks principais?"
      },
      {
        "role": "assistant",
        "content": "useState, useEffect, useContext, useReducer..."
      }
    ]
  }
]
```

**Como o sistema processa:**
1. Detecta array `messages` diretamente na conversa
2. Extrai `role` e `content` de cada mensagem
3. Valida que role é "user" ou "assistant"
4. Converte para formato interno

---

## ✅ FORMATO 3: Com `conversation.messages`

**Características:**
- Mensagens dentro de objeto `conversation`
- Variação do formato simplificado

**Exemplo:**
```json
[
  {
    "title": "Aprendendo React",
    "conversation": {
      "messages": [
        {
          "role": "user",
          "text": "O que são hooks?"
        },
        {
          "role": "assistant",
          "text": "Hooks são funções especiais..."
        }
      ]
    }
  }
]
```

**Como o sistema processa:**
1. Detecta caminho `conversation.messages`
2. Extrai mensagens (aceita `text` ou `content`)
3. Converte para formato interno

---

## ✅ FORMATO 4: Variações de `content`

**O sistema aceita múltiplas variações do campo de conteúdo:**

### 4.1 Content como string
```json
{
  "role": "user",
  "content": "Olá, como vai?"
}
```

### 4.2 Content.parts (array)
```json
{
  "role": "user",
  "content": {
    "parts": ["Olá", "como vai?"]
  }
}
```

### 4.3 Content.text
```json
{
  "role": "user",
  "content": {
    "text": "Olá, como vai?"
  }
}
```

### 4.4 Text direto (sem content)
```json
{
  "role": "user",
  "text": "Olá, como vai?"
}
```

**Como o sistema processa:**
- Tenta todos os formatos na ordem
- Pega o primeiro que encontrar
- Se for array de parts, junta tudo com `\n`

---

## 🔍 DETECÇÃO AUTOMÁTICA

O sistema detecta automaticamente qual formato está sendo usado:

```
1. Verifica se tem campo "conversations" → Formato já convertido
2. Verifica se é array → Formato ChatGPT
3. Para cada conversa no array:
   a. Tem "mapping"? → Extrai do mapping
   b. Tem "messages"? → Extrai do array
   c. Tem "conversation.messages"? → Extrai do nested
   d. Senão → Pula com log de erro
```

---

## 📊 EXEMPLO REAL: shared_conversations.json

```json
[
  {
    "title": "Diminuir latência BandLab",
    "mapping": null,
    "messages": [
      {
        "role": "user",
        "content": "Como diminuir a latência no BandLab?"
      },
      {
        "role": "assistant",
        "content": "Algumas dicas para reduzir latência..."
      }
    ]
  }
]
```

**Observações:**
- `mapping` é `null` (por isso o código antigo falhava)
- Mas tem `messages` direto ✅
- Agora funciona com a correção!

---

## ⚠️ FORMATOS NÃO SUPORTADOS

### ❌ Mensagens sem role
```json
{
  "content": "Sem campo role"
}
```

### ❌ Roles diferentes de user/assistant
```json
{
  "role": "system",  // ❌ Ignorado
  "content": "Você é um assistente..."
}
```

### ❌ Conversas vazias
```json
{
  "title": "Conversa vazia",
  "messages": []  // ❌ Pulada
}
```

---

## 🧪 TESTE CADA FORMATO

### Formato 1: conversations.json
```powershell
# Arquivo grande, 79 conversas
.\test-import-conversations-fixed.ps1
# Escolha opção 2
```

### Formato 2: shared_conversations.json
```powershell
# Arquivo pequeno, 3 conversas
.\test-import-conversations-fixed.ps1
# Escolha opção 1
```

### Formato 3: Criar teste customizado
```powershell
# Crie um arquivo test-custom.json:
@'
[
  {
    "title": "Teste",
    "messages": [
      {"role": "user", "content": "Olá"},
      {"role": "assistant", "content": "Oi!"}
    ]
  }
]
'@ | Out-File -FilePath test-custom.json -Encoding UTF8

# Teste:
.\test-import-conversations-fixed.ps1
# Escolha opção 4 e informe: test-custom.json
```

---

## 🎯 RESUMO

| Formato | Campo Principal | Exemplo |
|---------|----------------|---------|
| 1 - Completo | `mapping` | conversations.json |
| 2 - Simplificado | `messages` | shared_conversations.json |
| 3 - Nested | `conversation.messages` | Variações |
| 4 - Já convertido | `conversations` | Frontend processado |

**Todos os 4 formatos agora funcionam! 🎉**

---

**Arquivo:** `FORMATOS_SUPORTADOS.md`  
**Data:** 2026-04-28  
**Versão:** 1.0

