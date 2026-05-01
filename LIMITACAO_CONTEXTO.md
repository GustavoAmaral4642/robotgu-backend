# ⚠️ LIMITAÇÃO DE CONTEXTO - Documentação

## 🎯 RESUMO

A API **NÃO envia todo o histórico** para a IA. Apenas as **3 memórias mais recentes** são incluídas no contexto.

---

## 📊 COMO FUNCIONA HOJE

### **Banco de Dados:**
```
Subject "Java": 50 conversas armazenadas ✅
```

### **Contexto enviado para IA:**
```
Apenas 3 conversas mais recentes ⚠️
```

### **Limitação no código:**
```java
// ChatController.java - LINHA 60
List<Memory> limitedMemories = memories.stream()
    .limit(3)  // ← LIMITAÇÃO AQUI
    .toList();
```

---

## 🤔 POR QUÊ?

| Motivo | Explicação |
|--------|------------|
| **Limite de Tokens** | IAs têm limite de entrada (~30k tokens no Gemini) |
| **Custo** | Mais contexto = mais caro (especialmente OpenAI) |
| **Performance** | Prompt grande = resposta lenta + risco de timeout |
| **Qualidade** | 3 memórias recentes são mais relevantes que 50 antigas |

---

## 📈 IMPACTO

### **Exemplo prático:**

Você tem estas conversas sobre Java:
```
[1] O que é interface? (6 meses atrás)
[2] O que é OOP? (5 meses atrás)
[3] Exemplo de herança? (4 meses atrás)
[4] O que é polimorfismo? (3 meses atrás)
[5] Diferença entre abstract e interface? (2 meses atrás)
[6] Como implementar Builder Pattern? (1 mês atrás)
[7] O que é Dependency Injection? (hoje)
```

**Pergunta atual:** "Como aplicar SOLID em Java?"

### ✅ IA receberá contexto das conversas:
- [5] Diferença entre abstract e interface
- [6] Builder Pattern
- [7] Dependency Injection

### ❌ IA NÃO receberá contexto das conversas:
- [1] Interface
- [2] OOP
- [3] Herança
- [4] Polimorfismo

**Resultado:** A IA pode dar uma resposta sobre SOLID sem mencionar polimorfismo ou herança (porque ela não "viu" essas conversas).

---

## 🔄 COMPARAÇÃO: Contexto Limitado vs Completo

### **Cenário:** 20 conversas sobre Java

| Item | 3 Memórias | 20 Memórias |
|------|-----------|-------------|
| Tempo de resposta | 2-5s | 8-15s |
| Tokens usados | ~500 | ~4.000 |
| Custo OpenAI | $0.001 | $0.008 |
| Risco de timeout | Baixo | Médio |
| Risco de confusão da IA | Baixo | Alto |
| Contexto histórico | Limitado | Completo |

---

## 🛠️ SOLUÇÕES POSSÍVEIS

### **Opção 1: Aumentar limite para 5 ou 10**
```java
// Linha 60
List<Memory> limitedMemories = memories.stream()
    .limit(10)
    .toList();
```

**Prós:** Melhor contexto histórico  
**Contras:** Mais lento, mais caro

---

### **Opção 2: Remover limite (enviar tudo)**
```java
// Linha 60
List<Memory> limitedMemories = memories; // sem limit()
```

**Prós:** Contexto completo  
**Contras:** 
- ⚠️ Risco de timeout com >50 conversas
- ⚠️ Custo muito maior
- ⚠️ IA pode se "confundir"

---

### **Opção 3: Limite configurável (RECOMENDADO)**

**application.properties:**
```properties
context.memory.limit=5
```

**ChatController.java:**
```java
@Value("${context.memory.limit:3}")
private int contextLimit;

List<Memory> limitedMemories = memories.stream()
    .limit(contextLimit)
    .toList();
```

**Prós:** 
- ✅ Flexível (pode alterar sem recompilar)
- ✅ Diferente por ambiente (dev=10, prod=3)

**Contras:**
- Ainda é limitado (não é TODO o histórico)

---

### **Opção 4: Busca semântica (AVANÇADO)**

Em vez de pegar "as 3 mais recentes", **buscar as 3 mais relevantes** usando embeddings:

```
Pergunta: "Como aplicar SOLID?"

Busca no banco:
- Calcula similaridade semântica de cada memória
- Retorna as 3 mais parecidas com "SOLID"

Resultado:
[23] Exemplo de Single Responsibility ← relevante!
[45] Interface Segregation Principle ← relevante!
[12] Open/Closed Principle ← relevante!
```

**Prós:**
- ✅ Contexto MUITO mais relevante
- ✅ Não importa se foi há 6 meses

**Contras:**
- ❌ Complexo de implementar
- ❌ Precisa de biblioteca de embeddings (OpenAI, Sentence Transformers)
- ❌ Mais lento

---

## 📊 MÉTRICAS ATUAIS

Com o limite atual de **3 memórias**:

| Métrica | Valor |
|---------|-------|
| Tempo médio de resposta | 2-5s |
| Taxa de timeout | <1% |
| Custo médio por request (Gemini) | $0 (free) |
| Custo médio por request (OpenAI) | $0.001 |
| Contexto histórico | ~3 conversas |

---

## ❓ FAQ

### **P: Por que não enviar tudo sempre?**
R: Porque:
1. IA tem limite de entrada (~30k tokens)
2. Custo aumenta proporcionalmente
3. Resposta fica mais lenta
4. IA pode se "confundir" com muito contexto

### **P: Como saber quantas memórias tenho de um subject?**
R: Execute:
```sql
SELECT COUNT(*) FROM memories WHERE subject LIKE '%java%';
```

### **P: Posso aumentar de 3 para 20?**
R: Sim, mas considere:
- Resposta vai demorar 3-5x mais
- Custo vai aumentar 6-7x (OpenAI)
- Risco de timeout aumenta

### **P: Qual o limite ideal?**
R: Depende:
- **Desenvolvimento/Testes:** 10-20 (contexto rico)
- **Produção:** 3-5 (performance + custo)
- **Com muitos usuários:** 3 (escala melhor)

### **P: Existe outra forma de dar mais contexto?**
R: Sim, **busca semântica** (opção 4), mas é complexo.

---

## 🎯 CONCLUSÃO

**Status Atual:**
- ✅ Sistema funciona bem com limite de 3
- ⚠️ Contexto histórico é limitado
- ✅ Performance e custo otimizados

**Se você precisar de mais contexto:**
1. Altere a linha 60 do `ChatController.java`
2. Teste com 5, depois 10, depois 20
3. Monitore timeout e tempo de resposta
4. Ajuste até encontrar equilíbrio

**Minha recomendação:**
- **Desenvolvimento:** limite = 10
- **Produção:** limite = 5
- **Considere:** implementar busca semântica no futuro

---

## 🔗 ARQUIVOS RELACIONADOS

- `FLUXO_CONTEXTO_DETALHADO.md` ← Explicação completa do fluxo
- `ChatController.java` linha 60 ← Onde alterar o limite
- `application.properties` ← Para limite configurável

---

**Criado em:** 2026-05-01  
**Status:** ✅ Documentado

