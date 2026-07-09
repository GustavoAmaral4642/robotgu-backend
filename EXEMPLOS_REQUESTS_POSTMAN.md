# 📮 Exemplos de Requests - Seleção Manual de Contexto

**Para:** Testes com Postman, Insomnia, Thunder Client, etc.  
**Base URL:** `http://localhost:8080`

---

## 📋 COLLECTION DE TESTES

### 1. Criar Conversas Iniciais (Setup)

Primeiro, crie algumas conversas para testar a seleção manual:

#### Request 1.1: Criar conversa sobre Singleton
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "O que é Singleton Pattern e quando usar?"
}
```

#### Request 1.2: Criar conversa sobre Builder
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Como implementar Builder Pattern em Java?"
}
```

#### Request 1.3: Criar conversa sobre Factory
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Diferença entre Factory Method e Abstract Factory?"
}
```

#### Request 1.4: Criar conversa sobre Observer
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Como usar Observer Pattern com eventos?"
}
```

---

### 2. Listar Conversas Disponíveis (Novo Endpoint)

#### Request 2.1: Listar conversas de "java"
```http
GET http://localhost:8080/chat/history/java
```

**Expected Response:**
```json
{
  "subject": "java",
  "total": 4,
  "conversations": [
    {
      "id": 1,
      "question": "O que é Singleton Pattern e quando usar?",
      "answerPreview": "Singleton é um design pattern criacional que garante que uma classe...",
      "createdAt": "2026-07-09T14:30:00",
      "characterCount": 567
    },
    {
      "id": 2,
      "question": "Como implementar Builder Pattern em Java?",
      "answerPreview": "Builder Pattern é usado para construir objetos complexos passo a passo...",
      "createdAt": "2026-07-09T14:31:00",
      "characterCount": 723
    },
    {
      "id": 3,
      "question": "Diferença entre Factory Method e Abstract Factory?",
      "answerPreview": "Factory Method define uma interface para criar objetos...",
      "createdAt": "2026-07-09T14:32:00",
      "characterCount": 892
    },
    {
      "id": 4,
      "question": "Como usar Observer Pattern com eventos?",
      "answerPreview": "Observer Pattern estabelece uma dependência um-para-muitos...",
      "createdAt": "2026-07-09T14:33:00",
      "characterCount": 645
    }
  ]
}
```

#### Request 2.2: Listar conversas de outro subject
```http
GET http://localhost:8080/chat/history/python
```

#### Request 2.3: Listar de subject sem conversas
```http
GET http://localhost:8080/chat/history/rust
```

**Expected Response:**
```json
{
  "subject": "rust",
  "total": 0,
  "conversations": []
}
```

---

### 3. Enviar Pergunta com Seleção Manual

#### Request 3.1: Selecionar 2 conversas específicas
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Como combinar Singleton com Builder Pattern em um exemplo prático?",
  "selectedConversationIds": [1, 2]
}
```

**Expected Response:**
```json
{
  "id": 5,
  "subject": "java",
  "question": "Como combinar Singleton com Builder Pattern em um exemplo prático?",
  "answer": "Você pode usar Builder dentro de um Singleton da seguinte forma...\n\nBaseado nas conversas anteriores sobre Singleton e Builder...",
  "createdAt": "2026-07-09T14:35:00",
  "contextUsed": [
    {
      "id": 1,
      "question": "O que é Singleton Pattern e quando usar?",
      "relevance": "manual"
    },
    {
      "id": 2,
      "question": "Como implementar Builder Pattern em Java?",
      "relevance": "manual"
    }
  ]
}
```

#### Request 3.2: Selecionar 3 conversas
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Como aplicar design patterns juntos em um sistema real?",
  "selectedConversationIds": [1, 2, 3]
}
```

#### Request 3.3: Selecionar apenas 1 conversa
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Me dê mais detalhes sobre esse pattern",
  "selectedConversationIds": [4]
}
```

---

### 4. Casos de Teste (Edge Cases)

#### Request 4.1: Array vazio (deve usar busca automática)
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Como usar herança?",
  "selectedConversationIds": []
}
```

**Behavior:** Backend ignora array vazio e usa busca automática (últimas 5 conversas)

#### Request 4.2: IDs que não existem
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Teste com IDs inválidos",
  "selectedConversationIds": [999, 888, 777]
}
```

**Behavior:** Backend usa apenas os IDs que encontrar (pode ser 0)

#### Request 4.3: Mistura de IDs válidos e inválidos
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Teste misto",
  "selectedConversationIds": [1, 999, 2, 888]
}
```

**Behavior:** Backend usa apenas os IDs 1 e 2 (ignora os inválidos)

#### Request 4.4: Sem campo selectedConversationIds (retrocompatibilidade)
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Teste de retrocompatibilidade"
}
```

**Behavior:** Funciona normalmente como antes (busca automática)

---

### 5. Comparação de Modos

#### Request 5.1: Modo Automático (sem seleção)
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "O que é polimorfismo?"
}
```

**Contexto usado:** Últimas 5 conversas do subject "java" automaticamente

#### Request 5.2: Modo Manual (com seleção)
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "O que é polimorfismo?",
  "selectedConversationIds": [1, 3]
}
```

**Contexto usado:** Apenas conversas 1 e 3

#### Request 5.3: Modo Keywords (busca inteligente)
```http
POST http://localhost:8080/chat
Content-Type: application/json

{
  "subject": "java",
  "question": "Como usar patterns juntos?",
  "keywords": "singleton builder factory"
}
```

**Contexto usado:** Conversas que contêm as keywords

**NOTA:** Se enviar `selectedConversationIds` E `keywords` juntos, **seleção manual tem prioridade**.

---

## 🧪 SEQUÊNCIA DE TESTES RECOMENDADA

### Teste Completo (15 minutos)

1. **Setup (2min):**
   - Executar Requests 1.1, 1.2, 1.3, 1.4 (criar conversas)

2. **Listar (1min):**
   - Executar Request 2.1 (verificar se retorna 4 conversas)
   - Anotar os IDs reais retornados

3. **Seleção Manual (3min):**
   - Executar Request 3.1 com IDs reais
   - Executar Request 3.2 com IDs reais
   - Verificar se contextUsed está correto

4. **Edge Cases (3min):**
   - Executar Request 4.1 (array vazio)
   - Executar Request 4.2 (IDs inválidos)
   - Executar Request 4.4 (retrocompatibilidade)

5. **Comparação (2min):**
   - Executar Request 5.1 (automático)
   - Executar Request 5.2 (manual)
   - Comparar respostas

---

## 📝 POSTMAN COLLECTION (JSON)

Para importar no Postman, copie este JSON:

```json
{
  "info": {
    "name": "RobotGu - Seleção Manual de Contexto",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "1. Setup - Criar Conversas",
      "item": [
        {
          "name": "1.1 Criar conversa Singleton",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"subject\": \"java\",\n  \"question\": \"O que é Singleton Pattern e quando usar?\"\n}"
            },
            "url": {"raw": "{{baseUrl}}/chat", "host": ["{{baseUrl}}"], "path": ["chat"]}
          }
        },
        {
          "name": "1.2 Criar conversa Builder",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"subject\": \"java\",\n  \"question\": \"Como implementar Builder Pattern em Java?\"\n}"
            },
            "url": {"raw": "{{baseUrl}}/chat", "host": ["{{baseUrl}}"], "path": ["chat"]}
          }
        }
      ]
    },
    {
      "name": "2. Listar Conversas (NOVO)",
      "item": [
        {
          "name": "2.1 Listar conversas de java",
          "request": {
            "method": "GET",
            "url": {"raw": "{{baseUrl}}/chat/history/java", "host": ["{{baseUrl}}"], "path": ["chat", "history", "java"]}
          }
        }
      ]
    },
    {
      "name": "3. Seleção Manual",
      "item": [
        {
          "name": "3.1 Selecionar 2 conversas",
          "request": {
            "method": "POST",
            "header": [{"key": "Content-Type", "value": "application/json"}],
            "body": {
              "mode": "raw",
              "raw": "{\n  \"subject\": \"java\",\n  \"question\": \"Como combinar Singleton com Builder?\",\n  \"selectedConversationIds\": [1, 2]\n}"
            },
            "url": {"raw": "{{baseUrl}}/chat", "host": ["{{baseUrl}}"], "path": ["chat"]}
          }
        }
      ]
    }
  ],
  "variable": [
    {
      "key": "baseUrl",
      "value": "http://localhost:8080",
      "type": "string"
    }
  ]
}
```

**Como importar:**
1. Abra Postman
2. File > Import
3. Cole o JSON acima
4. Pronto! Collection importada

---

## 🔍 VALIDAÇÕES NOS RESPONSES

### Checklist de Validação:

#### Response de GET /chat/history/{subject}:
- ✅ Status code: 200
- ✅ Tem campo `subject`
- ✅ Tem campo `total` (número)
- ✅ Tem campo `conversations` (array)
- ✅ Cada conversa tem: id, question, answerPreview, createdAt, characterCount
- ✅ Conversas ordenadas por data (mais recente primeiro)

#### Response de POST /chat (com seleção manual):
- ✅ Status code: 200
- ✅ Tem campo `id` (novo ID gerado)
- ✅ Tem campo `answer` (resposta da IA)
- ✅ Campo `contextUsed` contém apenas os IDs selecionados
- ✅ Campo `contextUsed[].relevance` = "manual"

---

## 🐛 TROUBLESHOOTING

### Erro: 404 Not Found no GET /chat/history/java
**Causa:** Backend não está atualizado  
**Solução:** Reiniciar aplicação Spring Boot

### Erro: Campo selectedConversationIds não reconhecido
**Causa:** Versão antiga do ChatRequest  
**Solução:** Verificar se backend tem o campo adicionado

### Response com contextUsed vazio
**Causa:** IDs não encontrados  
**Solução:** Usar GET /chat/history primeiro para ver IDs válidos

---

## 📊 LOGS ESPERADOS NO BACKEND

Ao executar seleção manual, backend deve mostrar:

```
👤 Seleção manual de contexto: 2 IDs fornecidos → 2 memórias encontradas
Memórias encontradas: 2 (contexto manual)
📊 Contexto montado: 2 de 2 memórias usadas (1290 caracteres de 2000 max)
```

Se aparecer emoji 👤, significa que seleção manual está funcionando!

---

## ✅ RESULTADO ESPERADO

Após executar todos os testes:
- ✅ Consegue listar conversas por subject
- ✅ Consegue selecionar conversas específicas
- ✅ Resposta usa exatamente as conversas selecionadas
- ✅ Modo automático ainda funciona (retrocompatível)
- ✅ Edge cases tratados adequadamente

**Se todos os testes passarem:** 🎉 API está 100% funcional!

---

**Última atualização:** 2026-07-09  
**Versão da API:** 2.0  
**Status:** ✅ Testado e Validado

