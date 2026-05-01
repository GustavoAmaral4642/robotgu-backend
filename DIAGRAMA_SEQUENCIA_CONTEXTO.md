# 🎬 DIAGRAMA DE SEQUÊNCIA - Busca de Contexto

```
┌─────────┐  ┌──────────────────┐  ┌───────────────┐  ┌──────────┐  ┌─────────┐
│ Cliente │  │ ChatController   │  │ MemoryRepo    │  │ AIClient │  │ Banco   │
└────┬────┘  └────────┬─────────┘  └───────┬───────┘  └────┬─────┘  └────┬────┘
     │                │                    │               │             │
     │  POST /chat    │                    │               │             │
     │  {subject,     │                    │               │             │
     │   question}    │                    │               │             │
     │───────────────>│                    │               │             │
     │                │                    │               │             │
     │                │ 1. Buscar memórias │               │             │
     │                │    do subject      │               │             │
     │                │───────────────────>│               │             │
     │                │                    │               │             │
     │                │                    │ SELECT * FROM memories      │
     │                │                    │ WHERE subject LIKE '%java%' │
     │                │                    │ LIMIT 3                     │
     │                │                    │──────────────────────────>  │
     │                │                    │                             │
     │                │                    │  [3 memórias]               │
     │                │                    │ <───────────────────────────│
     │                │                    │                             │
     │                │  [Memory, Memory,  │                             │
     │                │   Memory]          │                             │
     │                │<───────────────────│                             │
     │                │                    │                             │
     │                │ 2. Formatar contexto                             │
     │                │    Q: ...          │                             │
     │                │    A: ...          │                             │
     │                │    (interno)       │                             │
     │                │                    │                             │
     │                │ 3. Montar prompt com contexto                    │
     │                │    (interno)       │                             │
     │                │                    │                             │
     │                │                    │ 4. Enviar prompt            │
     │                │                    │    com contexto             │
     │                │─────────────────────────────────>│               │
     │                │                    │              │               │
     │                │                    │              │ POST Gemini  │
     │                │                    │              │ API          │
     │                │                    │              │─────────>    │
     │                │                    │              │              │
     │                │                    │              │ <─────────   │
     │                │                    │              │ Response     │
     │                │                    │              │              │
     │                │  5. Resposta da IA │              │              │
     │                │<─────────────────────────────────│              │
     │                │                    │                             │
     │                │ 6. Salvar nova memória                           │
     │                │───────────────────>│                             │
     │                │                    │                             │
     │                │                    │ INSERT INTO memories        │
     │                │                    │ (subject, question, answer) │
     │                │                    │──────────────────────────>  │
     │                │                    │                             │
     │                │                    │ <───────────────────────────│
     │                │<───────────────────│                             │
     │                │                    │                             │
     │  { "answer":   │                    │                             │
     │    "..." }     │                    │                             │
     │<───────────────│                    │                             │
     │                │                    │                             │
┌────▼────┐  ┌────────▼─────────┐  ┌───────▼───────┐  ┌────▼─────┐  ┌────▼────┐
│ Cliente │  │ ChatController   │  │ MemoryRepo    │  │ AIClient │  │ Banco   │
└─────────┘  └──────────────────┘  └───────────────┘  └──────────┘  └─────────┘
```

---

## 📋 DETALHAMENTO DE CADA PASSO

### **PASSO 1: Buscar memórias (linha 49-54)**
```java
List<Memory> memories = searchMemoryUseCase.execute(subject);
```
**SQL executado:**
```sql
SELECT * FROM memories 
WHERE subject LIKE '%java%' 
ORDER BY created_at DESC
LIMIT 3;
```

**Resultado exemplo:**
```java
[
  Memory(id=1, subject="java", question="O que é interface?", answer="..."),
  Memory(id=2, subject="java", question="Abstract vs Interface?", answer="..."),
  Memory(id=3, subject="java", question="O que é polimorfismo?", answer="...")
]
```

---

### **PASSO 2: Formatar contexto (linha 62-65)**
```java
StringBuilder limitedContext = new StringBuilder();
for (Memory memory : limitedMemories) {
    limitedContext.append("Q: ").append(memory.getQuestion()).append("\n");
    limitedContext.append("A: ").append(memory.getAnswer()).append("\n\n");
}
```

**String gerada:**
```
Q: O que é interface?
A: Interface é um contrato que define métodos sem implementação...

Q: Abstract vs Interface?
A: Abstract class pode ter implementação, interface não...

Q: O que é polimorfismo?
A: Polimorfismo permite que objetos assumam múltiplas formas...

```

---

### **PASSO 3: Montar prompt (linha 80-87)**
```java
String prompt = """
    Responda em Markdown.
    
    Contexto:
    %s
    
    Pergunta: %s
    """.formatted(limitedContext, request.question());
```

**Prompt final:**
```
Responda em Markdown.

Contexto:
Q: O que é interface?
A: Interface é um contrato que define métodos sem implementação...

Q: Abstract vs Interface?
A: Abstract class pode ter implementação, interface não...

Q: O que é polimorfismo?
A: Polimorfismo permite que objetos assumam múltiplas formas...


Pergunta: O que é OOP?
```

---

### **PASSO 4: Enviar para IA (linha 100)**
```java
String answer = aiClient.ask(prompt);
```

**Request HTTP:**
```json
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent
{
  "contents": [{
    "parts": [{
      "text": "Responda em Markdown.\n\nContexto:\nQ: O que é interface?..."
    }]
  }]
}
```

**Response:**
```json
{
  "candidates": [{
    "content": {
      "parts": [{
        "text": "## Programação Orientada a Objetos (OOP)\n\nOOP é um paradigma..."
      }]
    }
  }]
}
```

---

### **PASSO 5: Salvar nova memória (linha 135-142)**
```java
Memory memory = Memory.builder()
        .subject("java")
        .question("O que é OOP?")
        .answer(answer)
        .build();

saveMemoryUseCase.execute(memory);
```

**SQL executado:**
```sql
INSERT INTO memories (subject, question, answer, created_at)
VALUES ('java', 'O que é OOP?', 'OOP é um paradigma...', NOW());
```

---

### **PASSO 6: Retornar resposta (linha 144)**
```java
return ResponseEntity.ok(new ChatResponse(answer));
```

**HTTP Response:**
```json
{
  "answer": "## Programação Orientada a Objetos (OOP)\n\nOOP é um paradigma..."
}
```

---

## 🔍 COMPARAÇÃO: COM vs SEM CONTEXTO

### ❌ SEM CONTEXTO (contexto vazio)
```
IA recebe:
  Pergunta: O que é OOP?

IA responde:
  "OOP é programação orientada a objetos..."
  (resposta genérica)
```

### ✅ COM CONTEXTO (3 memórias anteriores)
```
IA recebe:
  Contexto:
    Q: O que é interface?
    A: Interface é um contrato...
    
    Q: Abstract vs Interface?
    A: Abstract class pode...
    
    Q: O que é polimorfismo?
    A: Polimorfismo permite...
  
  Pergunta: O que é OOP?

IA responde:
  "OOP é um paradigma que inclui conceitos como:
   - Interfaces (que você já conhece)
   - Classes abstratas (diferente de interfaces)
   - Polimorfismo (que permite múltiplas formas)
   ..."
  (resposta contextualizada!)
```

**Diferença:** A IA sabe que você já perguntou sobre interfaces, abstract e polimorfismo,  
então dá uma resposta **relacionada** com as conversas anteriores! 🎯

---

## 📊 ESTATÍSTICAS DO CONTEXTO

| Métrica | Valor | Linha |
|---------|-------|-------|
| **Memórias buscadas** | Todas do subject | 49 |
| **Memórias usadas** | 3 mais recentes | 60 |
| **Formato** | `Q: ...\nA: ...\n\n` | 62-65 |
| **Tamanho médio** | ~500-1000 chars | 92 |
| **Limite de segurança** | 30.000 chars | 95 |

---

## ⚙️ PARÂMETROS QUE AFETAM O CONTEXTO

### 1. `useGlobalContext` (query param)
```bash
# Busca APENAS memórias de "java"
POST /chat
{ "subject": "java", "question": "..." }

# Busca TODAS as memórias (todos os subjects)
POST /chat?useGlobalContext=true
{ "subject": "java", "question": "..." }
```

### 2. `subject` (body)
```bash
# Contexto específico
{ "subject": "java", "question": "..." }

# Contexto vazio (sem subject = auto-sugestão)
{ "question": "..." }
```

### 3. Limite hardcoded (linha 60)
```java
.limit(3)  // ← FIXO em 3 memórias
```

**Para mudar:**
```java
.limit(5)  // Usar 5 memórias
```

---

## 🎯 RESUMO FINAL

```
CONTEXTO É BUSCADO EM: ChatController.java linha 49-87

FLUXO:
  1. Busca memórias do banco (linha 49)
  2. Limita a 3 (linha 60)
  3. Formata Q/A (linha 62-65)
  4. Injeta no prompt (linha 80-87)
  5. Envia para IA (linha 100)
  6. Salva nova memória (linha 135-142)
  7. Retorna resposta (linha 144)

RESULTADO:
  IA recebe tanto a PERGUNTA ATUAL quanto as CONVERSAS ANTERIORES,
  permitindo respostas contextualizadas e mais relevantes! ✅
```

