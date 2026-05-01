# ✅ KEYWORDS MANUAIS IMPLEMENTADAS!

## 🎯 MUDANÇA IMPLEMENTADA

Agora você **envia as keywords manualmente** no request!

---

## 📝 NOVO FORMATO DO REQUEST

### **Opção 1: COM keywords (busca inteligente)**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID em projetos grandes?",
  "keywords": "SOLID princípios design"  ← NOVO CAMPO!
}
```

### **Opção 2: SEM keywords (busca normal - 3 últimas)**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID em projetos grandes?"
}
```

---

## 🔄 FLUXO COMPLETO

```
1. Você envia keywords no request
   { "subject": "java", "question": "...", "keywords": "SOLID design" }
   
   ↓

2. Backend separa as keywords
   ["SOLID", "design"]
   
   ↓

3. FAZ SELECT no banco
   WHERE (question LIKE '%SOLID%' OR answer LIKE '%SOLID%' OR
          question LIKE '%design%' OR answer LIKE '%design%')
   
   ↓

4. Monta contexto com resultados
   Q: O que é SOLID?
   A: São 5 princípios...
   
   ↓

5. Envia para IA (contexto + pergunta)
   
   ↓

6. Salva resposta
```

---

## 📊 COMPARAÇÃO: COM vs SEM keywords

### ❌ SEM keywords (busca normal):
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID?"
}
```
**Resultado:** Busca as 3 últimas memórias de "java" (pode não ser relevante)

### ✅ COM keywords (busca inteligente):
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID?",
  "keywords": "SOLID princípios OOP"
}
```
**Resultado:** Busca memórias que contenham "SOLID" OU "princípios" OU "OOP" (muito mais relevante!)

---

## 💻 EXEMPLOS PRÁTICOS

### **Exemplo 1: Busca específica**

```powershell
$body = @{
    subject = "java"
    question = "Como implementar?"
    keywords = "Singleton Pattern design"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/chat" `
    -Method POST `
    -Body $body `
    -ContentType "application/json"
```

**SQL executado:**
```sql
SELECT * FROM memories 
WHERE subject = 'java'
  AND (
    question LIKE '%Singleton%' OR answer LIKE '%Singleton%' OR
    question LIKE '%Pattern%' OR answer LIKE '%Pattern%' OR
    question LIKE '%design%' OR answer LIKE '%design%'
  )
ORDER BY created_at DESC
LIMIT 5;
```

---

### **Exemplo 2: Múltiplas keywords**

```powershell
$body = @{
    subject = "java"
    question = "Diferenças principais?"
    keywords = "SOLID Clean Code princípios"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/chat" `
    -Method POST `
    -Body $body `
    -ContentType "application/json"
```

**Keywords usadas:** `["SOLID", "Clean", "Code", "princípios"]`

---

### **Exemplo 3: Sem keywords (fallback)**

```powershell
$body = @{
    subject = "python"
    question = "Como fazer list comprehension?"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/chat" `
    -Method POST `
    -Body $body `
    -ContentType "application/json"
```

**Resultado:** Usa busca normal (3 últimas memórias de "python")

---

## 🎯 COMO ESCOLHER BOAS KEYWORDS?

### ✅ BOAS keywords:
- Termos técnicos específicos: `SOLID`, `Singleton`, `Docker`, `REST`
- Conceitos principais: `padrões`, `princípios`, `design`, `arquitetura`
- Tecnologias: `Spring`, `React`, `PostgreSQL`

### ❌ EVITE keywords genéricas:
- Verbos comuns: `fazer`, `criar`, `usar`
- Artigos/preposições: `o`, `a`, `de`, `em`
- Palavras muito comuns: `código`, `programa`, `aplicação`

### **Exemplo RUIM:**
```json
{
  "keywords": "como fazer em java"
}
```
**Problema:** Muito genérico, vai encontrar tudo!

### **Exemplo BOM:**
```json
{
  "keywords": "SOLID Single Responsibility Principle"
}
```
**Resultado:** Contexto altamente específico!

---

## 🔍 LOGS PARA VERIFICAR

Quando você envia keywords, verá nos logs:

```
INFO : Recebendo pergunta sobre 'java': Como aplicar SOLID? [...]
INFO : 🧠 Busca inteligente com keywords fornecidas: [SOLID, princípios, design] → 2 memórias encontradas
INFO : Memórias encontradas: 2 (contexto keywords)
INFO : Chamando IA...
```

Sem keywords:
```
INFO : Busca normal (sem keywords): 3 memórias encontradas
```

---

## 📋 ESPECIFICAÇÃO TÉCNICA

### **ChatRequest.java:**
```java
public record ChatRequest(
    String subject,      // Obrigatório
    String question,     // Obrigatório
    String keywords      // OPCIONAL - keywords separadas por espaço
) {}
```

### **Formato das keywords:**
- Tipo: `String`
- Separador: espaço
- Exemplo: `"SOLID design padrões"`
- Limite: até 5 keywords (automático)
- Case-insensitive: `"SOLID"` = `"solid"`

---

## 🚀 COMPORTAMENTO

| Situação | Comportamento |
|----------|---------------|
| **Com keywords** | Busca por keywords (até 5 memórias) |
| **Sem keywords** | Busca normal (3 últimas memórias) |
| **Keywords sem resultado** | Fallback para busca normal |
| **Contexto global ativado** | Ignora keywords (busca tudo) |

---

## ⚙️ CONFIGURAÇÕES

- **Limite de keywords:** 5 (máximo)
- **Limite de memórias retornadas:** 5
- **Fallback automático:** ✅ Sim (se keywords não encontrarem nada)
- **Compatibilidade:** Frontend antigo continua funcionando (keywords é opcional)

---

## ✅ RESUMO EXECUTIVO

| Item | Status |
|------|--------|
| **Keywords manuais** | ✅ Implementado |
| **Campo opcional** | ✅ Sim (compatível com código antigo) |
| **Separador** | Espaço |
| **Limite** | 5 keywords |
| **Fallback** | ✅ Busca normal se não encontrar |
| **Logs detalhados** | ✅ Com emoji 🧠 |
| **Código compilado** | ✅ Sucesso! |

---

## 🧪 TESTES

Execute o script atualizado:
```powershell
.\test-keywords-manuais.ps1
```

Ele testa:
1. ✅ Request COM keywords
2. ✅ Request SEM keywords (fallback)
3. ✅ Keywords específicas

---

## 📚 PRÓXIMOS PASSOS

1. Reinicie a aplicação
2. Execute o teste: `.\test-keywords-manuais.ps1`
3. Verifique os logs (procure pelo 🧠)
4. Ajuste no frontend para enviar keywords quando necessário

---

**Status:** ✅ **PRONTO PARA USO!**  
**Mudança:** Keywords agora são **MANUAIS** (você controla!)  
**Compatibilidade:** ✅ Frontend antigo continua funcionando

