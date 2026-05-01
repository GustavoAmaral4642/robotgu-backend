# 🔍 FLUXO DE BUSCA DE CONTEXTO - Explicação Detalhada

## 📍 ONDE O CONTEXTO É BUSCADO

**Arquivo:** `ChatController.java`  
**Método:** `chat()` (linhas 37-151)  
**Momento:** ANTES de enviar a pergunta para a IA

---

## 📊 FLUXO COMPLETO (Passo a Passo)

```
┌─────────────────────────────────────────────────────────┐
│  1. USUÁRIO FAZ PERGUNTA                                │
│     POST /chat                                          │
│     { "subject": "java", "question": "O que é OOP?" }   │
└────────────────┬────────────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────────────┐
│  2. BUSCA MEMÓRIAS ANTERIORES                           │
│     📂 ChatController.java (linhas 49-54)               │
│                                                          │
│     if (useGlobalContext) {                             │
│         // Opção A: TODAS as memórias                   │
│         memories = memoryRepository.findAll();          │
│     } else {                                            │
│         // Opção B: APENAS do subject                   │
│         memories = searchMemoryUseCase.execute(subject);│
│     }                                                    │
└────────────────┬────────────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────────────┐
│  3. LIMITA CONTEXTO (evitar timeout)                    │
│     📂 ChatController.java (linhas 59-65)               │
│                                                          │
│     // Pega APENAS as 3 memórias mais recentes          │
│     limitedMemories = memories.stream().limit(3)        │
│                                                          │
│     // Monta string formatada:                          │
│     Q: Pergunta anterior 1                              │
│     A: Resposta anterior 1                              │
│                                                          │
│     Q: Pergunta anterior 2                              │
│     A: Resposta anterior 2                              │
│                                                          │
│     Q: Pergunta anterior 3                              │
│     A: Resposta anterior 3                              │
└────────────────┬────────────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────────────┐
│  4. MONTA O PROMPT FINAL                                │
│     📂 ChatController.java (linhas 68-87)               │
│                                                          │
│     String prompt = """                                 │
│         Responda em Markdown.                           │
│                                                          │
│         Contexto:                                       │
│         Q: O que é interface?                           │
│         A: Interface é um contrato...                   │
│                                                          │
│         Q: Diferença entre abstract class e interface?  │
│         A: Abstract class pode ter implementação...     │
│                                                          │
│         Pergunta: O que é OOP?                          │
│     """                                                 │
└────────────────┬────────────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────────────┐
│  5. ENVIA PARA IA                                       │
│     📂 ChatController.java (linha 100)                  │
│                                                          │
│     answer = aiClient.ask(prompt);                      │
│                                                          │
│     📂 GeminiClient.java ou OpenAiClient.java           │
│     → Faz request HTTP para API externa                 │
└────────────────┬────────────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────────────┐
│  6. SALVA NOVA MEMÓRIA                                  │
│     📂 ChatController.java (linhas 135-142)             │
│                                                          │
│     Memory memory = Memory.builder()                    │
│         .subject("java")                                │
│         .question("O que é OOP?")                       │
│         .answer(answer)                                 │
│         .build();                                       │
│                                                          │
│     saveMemoryUseCase.execute(memory);                  │
└────────────────┬────────────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────────────┐
│  7. RETORNA RESPOSTA                                    │
│     { "answer": "..." }                                 │
└─────────────────────────────────────────────────────────┘
```

---

## 🎯 CÓDIGO EXATO DA BUSCA DE CONTEXTO

### **Arquivo:** `ChatController.java`

#### **Linhas 49-54: Busca as memórias**
```java
// Busca memórias: global (todas) ou isoladas por subject
List<Memory> memories = useGlobalContext
        ? memoryRepository.findAll()  // ← CONTEXTO GLOBAL
        : (needsSubjectSuggestion
            ? List.of() // Se não tem subject, não busca contexto específico
            : searchMemoryUseCase.execute(subject)); // ← CONTEXTO POR SUBJECT
```

#### **Linhas 59-65: Limita e formata o contexto**
```java
// Limita contexto a 3 memórias mais recentes para evitar prompt muito longo
List<Memory> limitedMemories = memories.stream().limit(3).toList();
StringBuilder limitedContext = new StringBuilder();
for (Memory memory : limitedMemories) {
    limitedContext.append("Q: ").append(memory.getQuestion()).append("\n");
    limitedContext.append("A: ").append(memory.getAnswer()).append("\n\n");
}
```

#### **Linhas 68-87: Monta o prompt com contexto**
```java
String prompt = needsSubjectSuggestion ? """
        Classifique o assunto (max 5 palavras) e responda em Markdown.
        
        Formato:
        ASSUNTO: <assunto>
        RESPOSTA: <resposta>
        
        Contexto:    ← CONTEXTO INSERIDO AQUI
        %s
        
        Pergunta: %s
        """.formatted(limitedContext, request.question())
        : """
        Responda em Markdown (use ##, listas, ```código).
        
        Contexto:    ← CONTEXTO INSERIDO AQUI
        %s
        
        Pergunta: %s
        """.formatted(limitedContext, request.question());
```

---

## 🔑 PONTOS-CHAVE

### 1. **Duas formas de buscar contexto:**

| Parâmetro | Tipo de busca | SQL equivalente |
|-----------|---------------|-----------------|
| `useGlobalContext=false` (padrão) | Busca APENAS memórias do mesmo `subject` | `SELECT * FROM memories WHERE subject = ?` |
| `useGlobalContext=true` | Busca TODAS as memórias | `SELECT * FROM memories` |

### 2. **Limitação importante:**
```java
.limit(3)  // ← APENAS AS 3 MAIS RECENTES
```
**Por quê?** Para evitar:
- Timeout (prompt muito longo)
- Custo alto de API
- Resposta confusa da IA

### 3. **Formato do contexto:**
```
Q: Pergunta antiga
A: Resposta antiga

Q: Outra pergunta
A: Outra resposta
```

---

## 🛠️ COMO A BUSCA FUNCIONA (Backend)

### **SearchMemoryUseCase.java**
```java
public class SearchMemoryUseCase {
    public List<Memory> execute(String subject) {
        return memoryRepository.findBySubjectContainingIgnoreCase(subject);
    }
}
```

### **MemoryRepository.java**
```java
public interface MemoryRepository extends JpaRepository<MemoryEntity, Long> {
    List<MemoryEntity> findBySubjectContainingIgnoreCase(String subject);
    List<String> findAllSubjects();
}
```

### **SQL gerado:**
```sql
-- Busca por subject
SELECT * FROM memories 
WHERE LOWER(subject) LIKE LOWER('%java%')
ORDER BY created_at DESC;

-- Busca global
SELECT * FROM memories 
ORDER BY created_at DESC;
```

---

## 📊 EXEMPLO PRÁTICO COMPLETO

### **Request 1: Primeira pergunta**
```json
POST /chat
{
  "subject": "java",
  "question": "O que é uma interface?"
}
```

**Contexto buscado:** `[]` (vazio - nenhuma memória de "java")  
**Prompt enviado para IA:**
```
Responda em Markdown.

Contexto:


Pergunta: O que é uma interface?
```

**Memória salva:**
```json
{
  "subject": "java",
  "question": "O que é uma interface?",
  "answer": "Uma interface em Java é um contrato..."
}
```

---

### **Request 2: Segunda pergunta**
```json
POST /chat
{
  "subject": "java",
  "question": "Diferença entre interface e abstract class?"
}
```

**Contexto buscado:** 
```
[
  { question: "O que é uma interface?", answer: "Uma interface em Java..." }
]
```

**Prompt enviado para IA:**
```
Responda em Markdown.

Contexto:
Q: O que é uma interface?
A: Uma interface em Java é um contrato...


Pergunta: Diferença entre interface e abstract class?
```

**Memória salva:**
```json
{
  "subject": "java",
  "question": "Diferença entre interface e abstract class?",
  "answer": "Abstract class pode ter implementação..."
}
```

---

### **Request 3: Terceira pergunta**
```json
POST /chat
{
  "subject": "java",
  "question": "O que é polimorfismo?"
}
```

**Contexto buscado:** 
```
[
  { question: "O que é uma interface?", answer: "..." },
  { question: "Diferença entre interface e abstract class?", answer: "..." }
]
```

**Prompt enviado para IA:**
```
Responda em Markdown.

Contexto:
Q: O que é uma interface?
A: Uma interface em Java...

Q: Diferença entre interface e abstract class?
A: Abstract class pode ter implementação...


Pergunta: O que é polimorfismo?
```

---

### **Request 4: Quarta pergunta**
```json
POST /chat
{
  "subject": "java",
  "question": "Exemplo de herança?"
}
```

**Contexto buscado:** 
```
[
  { question: "O que é uma interface?", answer: "..." },
  { question: "Diferença entre interface e abstract class?", answer: "..." },
  { question: "O que é polimorfismo?", answer: "..." }
]
```

**Observação:** A IA agora tem **3 conversas anteriores** como contexto!  
✅ Ela sabe sobre interfaces, abstract class E polimorfismo  
✅ Pode dar exemplo de herança relacionando com esses conceitos

**Limitação:** Se houver 10 memórias sobre "java", serão usadas APENAS as 3 mais recentes!

---

## 🌐 EXEMPLO COM CONTEXTO GLOBAL

### **Request com `useGlobalContext=true`**
```json
POST /chat?useGlobalContext=true
{
  "subject": "java",
  "question": "Qual linguagem devo usar?"
}
```

**Contexto buscado:**
```
TODAS as memórias de TODOS os assuntos (limitado a 3 mais recentes):
[
  { subject: "python", question: "O que é list comprehension?", answer: "..." },
  { subject: "javascript", question: "O que é closure?", answer: "..." },
  { subject: "java", question: "O que é polimorfismo?", answer: "..." }
]
```

**Prompt enviado:**
```
Responda em Markdown.

Contexto:
Q: O que é list comprehension?
A: List comprehension em Python...

Q: O que é closure?
A: Closure em JavaScript...

Q: O que é polimorfismo?
A: Polimorfismo em Java...


Pergunta: Qual linguagem devo usar?
```

**Resultado:** A IA pode recomendar comparando Python, JavaScript e Java porque viu conversas sobre os 3!

---

## 🎯 RESUMO EXECUTIVO

| Item | Onde acontece | Linha |
|------|---------------|-------|
| **Busca contexto** | `ChatController.java` | 49-54 |
| **Limita a 3** | `ChatController.java` | 60 |
| **Formata Q/A** | `ChatController.java` | 62-65 |
| **Monta prompt** | `ChatController.java` | 68-87 |
| **Chama IA** | `ChatController.java` | 100 |
| **Salva nova memória** | `ChatController.java` | 135-142 |

---

## 🔧 COMO MODIFICAR O COMPORTAMENTO

### **1. Aumentar contexto de 3 para 5 memórias:**
```java
// Linha 60
List<Memory> limitedMemories = memories.stream().limit(5).toList();
```

### **2. Sempre usar contexto global:**
```java
// Linha 49-54
List<Memory> memories = memoryRepository.findAll();
```

### **3. Buscar por data (mais antigas primeiro):**
```java
// Linha 60
List<Memory> limitedMemories = memories.stream()
    .sorted(Comparator.comparing(Memory::getCreatedAt))
    .limit(3)
    .toList();
```

### **4. Adicionar mais informações no contexto:**
```java
// Linha 62-65
for (Memory memory : limitedMemories) {
    limitedContext.append("Assunto: ").append(memory.getSubject()).append("\n");
    limitedContext.append("Q: ").append(memory.getQuestion()).append("\n");
    limitedContext.append("A: ").append(memory.getAnswer()).append("\n");
    limitedContext.append("Data: ").append(memory.getCreatedAt()).append("\n\n");
}
```

---

## 🐛 DEBUG: Como ver o contexto sendo montado

Habilite log DEBUG em `application.properties`:
```properties
logging.level.com.robot.chat.gu=DEBUG
```

Você verá nos logs:
```
INFO  : Memórias encontradas: 3 (contexto isolado)
INFO  : Tamanho do prompt: 245 caracteres (contexto: 120 chars, pergunta: 30 chars)
```

---

## ✅ CONCLUSÃO

**O contexto é buscado e montado em:** `ChatController.java` (linhas 49-87)

**Fluxo:**
1. ✅ Busca memórias do banco (global ou por subject)
2. ✅ Limita a 3 mais recentes
3. ✅ Formata como "Q: ... A: ..."
4. ✅ Injeta no prompt
5. ✅ Envia para IA (Gemini/OpenAI)
6. ✅ Salva nova memória
7. ✅ Retorna resposta

**Esse contexto permite que a IA "lembre" das conversas anteriores e dê respostas mais relevantes!** 🎯

