# ⚡ QUICK FIX - Aumentar Contexto

## 🎯 SITUAÇÃO ATUAL

Apenas **3 memórias** são enviadas para a IA.

---

## ✅ SOLUÇÕES PRONTAS (Escolha UMA)

### **Opção A: Aumentar para 10 (RÁPIDO)**

**Tempo:** 1 minuto  
**Impacto:** Mais contexto, resposta um pouco mais lenta

**O que fazer:**
1. Abrir `ChatController.java`
2. Ir na linha 60
3. Trocar `.limit(3)` por `.limit(10)`
4. Reiniciar aplicação

**Código:**
```java
// ANTES (linha 60)
List<Memory> limitedMemories = memories.stream().limit(3).toList();

// DEPOIS
List<Memory> limitedMemories = memories.stream().limit(10).toList();
```

---

### **Opção B: Limite Configurável (RECOMENDADO)**

**Tempo:** 3 minutos  
**Impacto:** Pode mudar o limite sem recompilar

**O que fazer:**
1. Adicionar linha no `application.properties`
2. Adicionar variável no `ChatController.java`
3. Usar a variável no `.limit()`
4. Reiniciar aplicação

**Alterações:**

**1. application.properties:**
```properties
# Limite de memórias no contexto (3-20 recomendado)
context.memory.limit=5
```

**2. ChatController.java (adicionar após linha 32):**
```java
@Value("${context.memory.limit:3}")
private int contextLimit;
```

**3. ChatController.java (linha 60):**
```java
// ANTES
List<Memory> limitedMemories = memories.stream().limit(3).toList();

// DEPOIS
List<Memory> limitedMemories = memories.stream().limit(contextLimit).toList();
```

**Vantagem:** Pode testar com diferentes valores:
- Dev: `context.memory.limit=10`
- Produção: `context.memory.limit=5`

---

### **Opção C: Sem Limite (ARRISCADO)**

**Tempo:** 30 segundos  
**Impacto:** ⚠️ Pode dar timeout, custo alto, resposta lenta

**O que fazer:**
1. Abrir `ChatController.java`
2. Linha 60: remover o `.limit(3)`

**Código:**
```java
// ANTES
List<Memory> limitedMemories = memories.stream().limit(3).toList();

// DEPOIS
List<Memory> limitedMemories = memories; // sem filtro
```

⚠️ **Só recomendo se:**
- Você sabe que terá <20 memórias por subject
- Está usando Gemini (free, sem custo)
- Não se importa com resposta lenta (5-10s)

---

## 📊 COMPARAÇÃO

| Opção | Tempo impl. | Flexibilidade | Risco | Recomendado para |
|-------|-------------|---------------|-------|------------------|
| **A: Fixo em 10** | 1 min | Baixa | Baixo | Teste rápido |
| **B: Configurável** | 3 min | Alta ✅ | Baixo | Produção ✅ |
| **C: Sem limite** | 30 seg | Nenhuma | Alto ⚠️ | Só desenvolvimento |

---

## 🚀 QUER QUE EU IMPLEMENTE?

Qual opção você prefere? Responda:
- **"A"** = Fixo em 10
- **"B"** = Configurável (recomendado)
- **"C"** = Sem limite (arriscado)
- **"Nada"** = Deixar em 3 (atual)

Posso implementar AGORA! 🎯

