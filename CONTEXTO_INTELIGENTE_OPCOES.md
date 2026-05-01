# 🧠 CONTEXTO INTELIGENTE - Opções de Implementação

## 🎯 SUA IDEIA (EXCELENTE!)

**Proposta:** Em vez de enviar "as 3 últimas memórias", enviar memórias **relevantes** baseadas em palavras-chave.

---

## ✅ 4 OPÇÕES (da mais simples para mais avançada)

---

### **OPÇÃO 1: Keywords no Request (SIMPLES - 15 min)**

**Como funciona:**
- Frontend envia `keywords` junto com `question`
- Backend busca memórias contendo essas palavras
- Envia até 5 memórias relacionadas

**Request:**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID?",
  "keywords": "SOLID princípios design padrão"  ← NOVO!
}
```

**Backend busca:**
```sql
SELECT * FROM memories 
WHERE subject = 'java'
  AND (
    question LIKE '%SOLID%' OR answer LIKE '%SOLID%' OR
    question LIKE '%princípios%' OR answer LIKE '%princípios%' OR
    question LIKE '%design%' OR answer LIKE '%design%' OR
    question LIKE '%padrão%' OR answer LIKE '%padrão%'
  )
LIMIT 5;
```

**Prós:**
- ✅ Simples de implementar (15 minutos)
- ✅ Usuário tem controle total
- ✅ Funciona bem

**Contras:**
- ⚠️ Usuário precisa pensar nas keywords
- ⚠️ Busca exata (não entende sinônimos)

**Complexidade:** ⭐ (muito fácil)

---

### **OPÇÃO 2: IA Extrai Keywords Automaticamente (MÉDIO - 30 min)**

**Como funciona:**
- Frontend envia APENAS `question`
- Backend pede para IA extrair keywords da pergunta
- Busca memórias com essas keywords
- Envia contexto + responde a pergunta

**Request:**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar os princípios SOLID em projetos Java?"
}
```

**Backend (2 chamadas à IA):**

**1ª chamada - Extração de keywords:**
```
Prompt: "Extraia até 5 palavras-chave desta pergunta: 
'Como aplicar os princípios SOLID em projetos Java?'"

Resposta IA: "SOLID, princípios, design, padrões, orientação objetos"
```

**2ª chamada - Resposta com contexto:**
```
Busca no banco: memórias contendo essas keywords
Monta prompt com contexto encontrado
Responde a pergunta
```

**Prós:**
- ✅ Automático (usuário não faz nada)
- ✅ Keywords sempre relevantes
- ✅ Funciona muito bem

**Contras:**
- ⚠️ 2 chamadas à IA (2x mais lento)
- ⚠️ 2x mais custo (se usar OpenAI)
- ⚠️ Busca ainda é exata

**Complexidade:** ⭐⭐ (médio)

---

### **OPÇÃO 3: Busca Full-Text no Banco (MÉDIO - 45 min)**

**Como funciona:**
- Frontend envia `question` normalmente
- Backend extrai palavras importantes da pergunta (sem IA)
- Usa busca full-text do SQLite
- Ranqueia resultados por relevância

**Request:**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID em Java?"
}
```

**Backend:**
```java
// Extrai palavras (sem stopwords: "como", "em", "o", "a")
String[] keywords = extractKeywords(question); 
// resultado: ["aplicar", "SOLID", "Java"]

// Busca full-text
SELECT *, 
  (CASE 
    WHEN question LIKE '%SOLID%' THEN 10 
    WHEN answer LIKE '%SOLID%' THEN 5 
    ELSE 0 
  END) as relevance
FROM memories
WHERE subject = 'java'
  AND (question LIKE '%SOLID%' OR answer LIKE '%SOLID%')
ORDER BY relevance DESC
LIMIT 5;
```

**Prós:**
- ✅ Automático
- ✅ Não precisa de 2 chamadas à IA
- ✅ Ranqueia por relevância
- ✅ Rápido

**Contras:**
- ⚠️ Precisa criar índice full-text no banco
- ⚠️ Não entende sinônimos

**Complexidade:** ⭐⭐ (médio)

---

### **OPÇÃO 4: Busca Semântica com Embeddings (AVANÇADO - 2-3 horas)**

**Como funciona:**
- Cada memória é convertida em "embedding" (vetor numérico)
- Pergunta é convertida em embedding
- Busca memórias com embeddings mais similares
- Entende sinônimos e contexto!

**Request:**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID?"
}
```

**Backend:**
```java
// 1. Converte pergunta em embedding (vetor de 1536 números)
float[] questionEmbedding = openAI.createEmbedding("Como aplicar SOLID?");
// [0.12, -0.45, 0.78, ...]

// 2. Busca memórias com embeddings similares
SELECT * FROM memories
WHERE subject = 'java'
ORDER BY cosine_similarity(embedding, questionEmbedding) DESC
LIMIT 5;

// Encontra:
// - "Princípios de design orientado a objetos" (não tem "SOLID" mas é relacionado!)
// - "Single Responsibility Principle" ✅
// - "Como criar classes coesas" (relacionado!)
```

**Prós:**
- ✅ **MUITO** inteligente
- ✅ Entende sinônimos ("SOLID" = "princípios OOP")
- ✅ Encontra memórias relacionadas semanticamente
- ✅ Melhor qualidade de contexto

**Contras:**
- ⚠️ Complexo de implementar
- ⚠️ Precisa armazenar embeddings no banco (nova coluna)
- ⚠️ Precisa chamar API de embedding (OpenAI/Google)
- ⚠️ Custo adicional
- ⚠️ Mais lento na primeira implementação

**Complexidade:** ⭐⭐⭐⭐⭐ (muito avançado)

---

## 📊 COMPARAÇÃO DAS 4 OPÇÕES

| Critério | Opção 1 (Keywords) | Opção 2 (IA extrai) | Opção 3 (Full-text) | Opção 4 (Embeddings) |
|----------|-------------------|---------------------|---------------------|----------------------|
| **Tempo implementação** | 15 min | 30 min | 45 min | 2-3 horas |
| **Complexidade** | ⭐ | ⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐⭐ |
| **Qualidade contexto** | Boa | Muito boa | Boa | Excelente |
| **Velocidade** | Rápido | Lento (2 IAs) | Rápido | Médio |
| **Custo** | Baixo | Alto | Baixo | Médio |
| **Automático?** | ❌ (usuário digita) | ✅ | ✅ | ✅ |
| **Entende sinônimos?** | ❌ | ❌ | ❌ | ✅ |
| **Escalabilidade** | ✅ | ⚠️ | ✅ | ✅ |

---

## 🎯 MINHA RECOMENDAÇÃO

### **Para AGORA (MVP):** **OPÇÃO 1** (Keywords no request)
- Rápido de implementar (15 min)
- Funciona bem
- Você testa a ideia
- Pode fazer upgrade depois

### **Para PRODUÇÃO (melhor UX):** **OPÇÃO 3** (Full-text automático)
- Automático (usuário não faz nada)
- Rápido
- Qualidade boa
- Sem custo adicional

### **Para FUTURO (IA de ponta):** **OPÇÃO 4** (Embeddings semânticos)
- Qualidade máxima
- Como ChatGPT faz
- Vale o investimento se app crescer

---

## 💻 EXEMPLOS DE CÓDIGO

### **OPÇÃO 1: Keywords no Request (MAIS SIMPLES)**

**ChatRequest.java:**
```java
public record ChatRequest(
    String subject,
    String question,
    String keywords  // ← NOVO CAMPO (opcional)
) {}
```

**ChatController.java:**
```java
// Busca inteligente por keywords
List<Memory> memories;

if (request.keywords() != null && !request.keywords().isEmpty()) {
    // BUSCA POR KEYWORDS
    memories = memoryRepository.searchByKeywords(subject, request.keywords());
    log.info("Buscando contexto por keywords: {}", request.keywords());
} else {
    // BUSCA NORMAL (3 últimas)
    memories = searchMemoryUseCase.execute(subject).stream().limit(3).toList();
    log.info("Buscando 3 últimas memórias (sem keywords)");
}
```

**MemoryRepository.java:**
```java
@Query("""
    SELECT m FROM MemoryEntity m 
    WHERE m.subject = :subject 
      AND (
        LOWER(m.question) LIKE %:keyword1% OR LOWER(m.answer) LIKE %:keyword1% OR
        LOWER(m.question) LIKE %:keyword2% OR LOWER(m.answer) LIKE %:keyword2% OR
        LOWER(m.question) LIKE %:keyword3% OR LOWER(m.answer) LIKE %:keyword3%
      )
    ORDER BY m.createdAt DESC
    LIMIT 5
""")
List<MemoryEntity> searchByKeywords(
    @Param("subject") String subject,
    @Param("keyword1") String keyword1,
    @Param("keyword2") String keyword2,
    @Param("keyword3") String keyword3
);
```

**Frontend (exemplo):**
```javascript
// Usuário digita pergunta + keywords separadas
const keywords = "SOLID princípios design";

fetch('/chat', {
  method: 'POST',
  body: JSON.stringify({
    subject: 'java',
    question: 'Como aplicar SOLID?',
    keywords: keywords  // ← NOVO
  })
});
```

---

### **OPÇÃO 2: IA Extrai Keywords Automaticamente**

**ChatController.java:**
```java
// 1ª CHAMADA: Extrai keywords da pergunta
String extractionPrompt = "Extraia até 5 palavras-chave principais desta pergunta " +
    "(responda APENAS as palavras separadas por vírgula): " + request.question();

String keywordsString = aiClient.ask(extractionPrompt);
// Resultado: "SOLID, princípios, design, orientação objetos, padrões"

log.info("Keywords extraídas: {}", keywordsString);

// 2ª CHAMADA: Busca contexto usando keywords
List<Memory> memories = memoryRepository.searchByKeywords(subject, keywordsString);

// 3ª CHAMADA: Responde com contexto
String answer = aiClient.ask(promptComContexto);
```

**Prós:** Automático  
**Contras:** 3 chamadas à IA (lento)

---

### **OPÇÃO 3: Full-Text Automático (SEM IA)**

**ChatController.java:**
```java
// Extrai palavras da pergunta (sem IA)
String[] keywords = extractKeywords(request.question());
// ["SOLID", "aplicar", "Java"]

// Busca memórias relevantes
List<Memory> memories = memoryRepository.fullTextSearch(subject, keywords);

// Só 1 chamada à IA (com contexto)
String answer = aiClient.ask(promptComContexto);
```

**Método auxiliar:**
```java
private String[] extractKeywords(String question) {
    // Remove stopwords
    String[] stopwords = {"o", "a", "de", "para", "em", "como", "que", "é"};
    
    return Arrays.stream(question.toLowerCase().split("\\s+"))
        .filter(word -> word.length() > 3)
        .filter(word -> !Arrays.asList(stopwords).contains(word))
        .toArray(String[]::new);
}
```

---

### **OPÇÃO 4: Embeddings Semânticos (AVANÇADO)**

**Estrutura do banco:**
```sql
ALTER TABLE memories ADD COLUMN embedding BLOB;
-- Armazena vetor de 1536 floats (OpenAI)
```

**ChatController.java:**
```java
// 1. Converte pergunta em embedding
float[] questionEmbedding = openAiClient.createEmbedding(request.question());

// 2. Busca memórias similares por cosine similarity
List<Memory> memories = memoryRepository.findSimilar(subject, questionEmbedding, 5);

// 3. Responde com contexto
String answer = aiClient.ask(promptComContexto);
```

**OpenAiClient.java (novo método):**
```java
public float[] createEmbedding(String text) {
    Map<String, Object> request = Map.of(
        "model", "text-embedding-ada-002",
        "input", text
    );
    
    Map<String, Object> response = restClient.post()
        .uri("https://api.openai.com/v1/embeddings")
        .header("Authorization", "Bearer " + apiKey)
        .body(request)
        .retrieve()
        .body(Map.class);
    
    return (float[]) response.get("data").get(0).get("embedding");
}
```

---

## 🚀 QUAL OPÇÃO VOCÊ QUER?

Posso implementar AGORA qualquer uma delas:

| Opção | Recomendação | Tempo | Próximo passo |
|-------|--------------|-------|---------------|
| **1 - Keywords manual** | ⭐ Teste rápido | 15 min | Digite **"1"** |
| **2 - IA extrai keywords** | ⚠️ Lento | 30 min | Digite **"2"** |
| **3 - Full-text automático** | ⭐⭐⭐ MELHOR! | 45 min | Digite **"3"** |
| **4 - Embeddings semânticos** | 🚀 Futuro | 2-3h | Digite **"4"** |

**Ou posso implementar em fases:**
- Fase 1: Opção 1 (hoje - 15 min)
- Fase 2: Opção 3 (amanhã - 45 min)
- Fase 3: Opção 4 (quando precisar - 2-3h)

**Qual você prefere? Responda "1", "2", "3", "4" ou "fases"**

Vou implementar IMEDIATAMENTE! 🎯

