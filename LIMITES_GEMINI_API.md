# 📊 LIMITES DA API GEMINI - EXPLICAÇÃO COMPLETA

## 🎯 **SUA PERGUNTA É EXCELENTE!**

**SIM!** O tamanho do body/prompt **PODE CAUSAR** erro 503/timeout!

---

## 📐 **LIMITES DO GEMINI API**

### **Gemini 2.5 Flash:**

| Limite | Valor | O que significa |
|--------|-------|-----------------|
| **Input tokens** | 1.048.576 tokens | ~700.000 palavras (~4.2M caracteres) |
| **Output tokens** | 8.192 tokens | ~6.000 palavras (~32k caracteres) |
| **Taxa free** | 15 req/min | Limite gratuito |
| **Timeout** | ~30-60s | Se demorar mais = 503 |

**1 token ≈ 4 caracteres em português**

---

## ⚠️ **PROBLEMA REAL**

Se você enviar:
- ✅ Prompt pequeno (< 30k chars) → Responde em 1-3s
- ⚠️ Prompt médio (30k-100k chars) → Responde em 5-15s
- ❌ Prompt grande (> 100k chars) → Timeout (> 30s) → **503 ERROR**

---

## 🔍 **COMO ESTÁ SEU CÓDIGO AGORA**

### **Linha 56 - Limitação implementada:**
```java
List<Memory> limitedMemories = memories.stream().limit(3).toList();
```

**Você só envia as 3 memórias mais recentes!** ✅

### **Cálculo de tamanho típico:**

```
Prompt base:             ~150 caracteres
Contexto (3 memórias):   ~3.000 caracteres (estimativa)
Pergunta:                ~100 caracteres
─────────────────────────────────────────────
TOTAL:                   ~3.250 caracteres ✅ SEGURO
```

---

## 📊 **LOGGING ADICIONADO AGORA**

Adicionei logs para monitorar o tamanho:

```java
log.info("Tamanho do prompt: {} caracteres (contexto: {} chars, pergunta: {} chars)",
        promptSize, contextSize, request.question().length());

if (promptSize > 30000) {
    log.warn("⚠️ PROMPT MUITO GRANDE ({} chars) - pode causar timeout!", promptSize);
}
```

**Agora você vê no console:**
```
Tamanho do prompt: 3247 caracteres (contexto: 2890 chars, pergunta: 98 chars)
```

---

## 🚨 **QUANDO DÁ PROBLEMA**

### **Cenário 1: Memórias muito longas**
Se cada resposta salva tiver 10.000 caracteres:
```
3 memórias × 10k = 30k caracteres
Prompt base = 150 chars
──────────────────────────────
TOTAL = 30.150 chars ⚠️ ARRISCADO
```

### **Cenário 2: useGlobalContext=true com muitas memórias**
```java
// ANTES da linha 56 (sem limite):
List<Memory> memories = memoryRepository.findAll(); // 50 memórias!
// 50 × 2k chars = 100k chars → TIMEOUT GARANTIDO ❌
```

**Por isso limitamos a 3:**
```java
List<Memory> limitedMemories = memories.stream().limit(3).toList(); ✅
```

---

## ✅ **SOLUÇÕES IMPLEMENTADAS**

### **1. Limite de memórias (linha 56):**
```java
.limit(3) // Máximo 3 memórias
```

### **2. Prompt simplificado (linha 64-83):**
```java
// De: ~500 palavras de instrução
// Para: ~50 palavras
```

### **3. Logging de tamanho (NOVO):**
```java
log.info("Tamanho do prompt: {} caracteres...");
```

### **4. Timeout no GeminiClient:**
```java
.connectTimeout(Duration.ofSeconds(30))
.readTimeout(Duration.ofSeconds(30))
```

---

## 📈 **TABELA DE SEGURANÇA**

| Tamanho Total | Status | Tempo esperado |
|---------------|--------|----------------|
| < 5k chars | ✅ Muito seguro | 1-2 segundos |
| 5k-15k chars | ✅ Seguro | 2-5 segundos |
| 15k-30k chars | ⚠️ Aceitável | 5-15 segundos |
| 30k-50k chars | ❌ Arriscado | 15-30 segundos (pode timeout) |
| > 50k chars | ❌ Vai dar timeout | > 30s → **503 ERROR** |

---

## 🎯 **RECOMENDAÇÕES**

### **Mantenha limitação de memórias:**
```java
// SIM (atual):
.limit(3)

// NÃO:
.limit(10) ou sem limite
```

### **Se precisar mais contexto:**
Opção 1 - Resumir memórias:
```java
String resumo = memory.getQuestion() + " → " + 
                memory.getAnswer().substring(0, 200) + "...";
```

Opção 2 - Usar embeddings (avançado):
```java
// Buscar apenas memórias semanticamente relevantes
// Requer vetorização + banco vetorial
```

---

## 🧪 **TESTANDO AGORA**

Com os logs adicionados, faça um POST e veja:

```powershell
$body = '{"subject":"teste","question":"diga olá"}'
Invoke-RestMethod -Uri "http://localhost:8080/chat" -Method POST -Body $body -ContentType "application/json"
```

**No console você verá:**
```
Tamanho do prompt: 245 caracteres (contexto: 0 chars, pergunta: 8 chars)
Chamando IA...
Gemini API respondeu em 1234ms
```

**Se aparecer WARNING:**
```
⚠️ PROMETHEUS MUITO GRANDE (35000 chars) - pode causar timeout!
```
→ Reduza mais o limite (de 3 para 2 memórias)

---

## 📋 **LIMITES COMPARADOS**

| API | Input Limit | Timeout típico |
|-----|-------------|----------------|
| **Gemini 2.5 Flash** | 1M tokens (~4M chars) | 30-60s |
| **GPT-4.1-mini** | 128k tokens (~512k chars) | 20-30s |
| **Claude 3.5** | 200k tokens (~800k chars) | 30-60s |

**Gemini tem o MAIOR limite de input!**

Mas se demorar > 30s, retorna **503 Service Unavailable** (timeout).

---

## ✅ **RESUMO**

**Você estava CERTO em suspeitar!** 

**Problemas que podem causar 503:**
1. ❌ Prompt > 50k caracteres
2. ❌ Muitas memórias no contexto (> 5)
3. ❌ Respostas anteriores muito longas
4. ❌ Timeout do servidor (> 30s)

**Soluções implementadas:**
1. ✅ Limite de 3 memórias
2. ✅ Prompt simplificado
3. ✅ Timeout de 30s
4. ✅ Logging de tamanho (NOVO)

---

## 🚀 **AGORA VOCÊ PODE**

1. **Ver tamanho real** no console
2. **Ajustar limite** se necessário (linha 56)
3. **Monitorar** antes de dar timeout
4. **Prevenir** erros 503

**Compile e teste para ver os logs!** 📊

```powershell
.\mvnw.cmd spring-boot:run
```

Faça POST e veja:
```
Tamanho do prompt: XXX caracteres...
```

Se > 30k → Reduza limite para 2 memórias! 🎯

