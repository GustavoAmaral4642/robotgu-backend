# ⚡ RESUMO RÁPIDO - Onde o Contexto é Buscado

## 📍 ARQUIVO E LINHA EXATOS

**📂 Arquivo:** `ChatController.java`  
**📍 Linhas:** 49-87  
**⏰ Momento:** ANTES de chamar a IA

---

## 🎯 CÓDIGO EXATO

```java
// ========================================
// PASSO 1: BUSCA MEMÓRIAS (linhas 49-54)
// ========================================
List<Memory> memories = useGlobalContext
    ? memoryRepository.findAll()              // Opção A: TODAS
    : searchMemoryUseCase.execute(subject);   // Opção B: APENAS do subject


// ========================================
// PASSO 2: LIMITA A 3 (linha 60)
// ========================================
List<Memory> limitedMemories = memories.stream().limit(3).toList();


// ========================================
// PASSO 3: FORMATA (linhas 61-65)
// ========================================
StringBuilder limitedContext = new StringBuilder();
for (Memory memory : limitedMemories) {
    limitedContext.append("Q: ").append(memory.getQuestion()).append("\n");
    limitedContext.append("A: ").append(memory.getAnswer()).append("\n\n");
}


// ========================================
// PASSO 4: MONTA PROMPT (linhas 80-87)
// ========================================
String prompt = """
    Responda em Markdown.
    
    Contexto:            ← CONTEXTO INSERIDO AQUI
    %s
    
    Pergunta: %s
    """.formatted(limitedContext, request.question());


// ========================================
// PASSO 5: CHAMA IA (linha 100)
// ========================================
String answer = aiClient.ask(prompt);
```

---

## 🔄 FLUXO VISUAL SIMPLIFICADO

```
POST /chat                           ChatController.java
{ subject, question }                     │
     │                                    │
     │                              ┌─────▼─────┐
     │                              │ Linha 49  │
     │                              │ Busca     │
     │                              │ Memórias  │
     │                              └─────┬─────┘
     │                                    │
     │                              ┌─────▼─────┐
     │                              │ Linha 60  │
     │                              │ Limita a 3│
     │                              └─────┬─────┘
     │                                    │
     │                              ┌─────▼─────┐
     │                              │ Linha 62  │
     │                              │ Formata   │
     │                              │ Q: ...    │
     │                              │ A: ...    │
     │                              └─────┬─────┘
     │                                    │
     │                              ┌─────▼─────┐
     │                              │ Linha 80  │
     │                              │ Monta     │
     │                              │ Prompt    │
     │                              └─────┬─────┘
     │                                    │
     │                              ┌─────▼─────┐
     │                              │ Linha 100 │
     │                              │ Chama IA  │
     ▼                              └───────────┘
{ answer }
```

---

## 📊 EXEMPLO REAL

### Request:
```json
POST /chat
{
  "subject": "java",
  "question": "O que é OOP?"
}
```

### Banco de Dados (antes da pergunta):
```sql
SELECT * FROM memories WHERE subject LIKE '%java%' LIMIT 3;
```

| ID | Subject | Question | Answer |
|----|---------|----------|--------|
| 1 | java | O que é interface? | Interface é um contrato... |
| 2 | java | Diferença entre abstract e interface? | Abstract class pode... |

### Contexto Montado (linha 62-65):
```
Q: O que é interface?
A: Interface é um contrato...

Q: Diferença entre abstract e interface?
A: Abstract class pode...

```

### Prompt Final (linha 80-87):
```
Responda em Markdown.

Contexto:
Q: O que é interface?
A: Interface é um contrato...

Q: Diferença entre abstract e interface?
A: Abstract class pode...


Pergunta: O que é OOP?
```

### IA recebe esse prompt completo! ✅

---

## 🎯 RESPOSTA DIRETA

**Onde o contexto é buscado?**  
→ `ChatController.java` linha **49**

**Onde é formatado?**  
→ `ChatController.java` linhas **62-65**

**Onde é inserido no prompt?**  
→ `ChatController.java` linhas **80-87**

**Quantas memórias?**  
→ **3 mais recentes** (linha 60)

**Como busca?**  
→ Por `subject` (padrão) ou global (com `useGlobalContext=true`)

---

**Arquivo completo:** `FLUXO_CONTEXTO_DETALHADO.md` (explicação extensa)

