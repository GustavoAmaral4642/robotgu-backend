# ⚡ KEYWORDS MANUAIS - GUIA RÁPIDO

## ✅ MUDANÇA IMPLEMENTADA

Agora você **envia keywords manualmente** como parâmetro!

---

## 📝 NOVO REQUEST

### **COM keywords (busca inteligente):**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar?",
  "keywords": "SOLID design"  ← NOVO!
}
```

### **SEM keywords (busca normal):**
```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar?"
}
```

---

## 🔄 FLUXO

```
1. Você envia keywords
   ↓
2. Backend faz SELECT com essas keywords
   ↓
3. Monta contexto
   ↓
4. Envia para IA
```

---

## 📊 COMPARAÇÃO

| Request | Contexto buscado |
|---------|------------------|
| **COM keywords** | Memórias contendo "SOLID" OU "design" |
| **SEM keywords** | 3 últimas memórias do subject |

---

## 🎯 EXEMPLOS

### **Exemplo 1: Busca específica**
```json
{
  "subject": "java",
  "question": "Como implementar?",
  "keywords": "Singleton Pattern"
}
```
**SQL:** `WHERE question/answer LIKE '%Singleton%' OR ... LIKE '%Pattern%'`

### **Exemplo 2: Múltiplas keywords**
```json
{
  "subject": "java",
  "question": "Diferenças?",
  "keywords": "SOLID Clean Code princípios"
}
```
**SQL:** Busca por "SOLID" OU "Clean" OU "Code" OU "princípios"

---

## ✅ BOAS KEYWORDS

- ✅ Termos técnicos: `SOLID`, `Docker`, `REST`
- ✅ Conceitos: `padrões`, `design`, `arquitetura`
- ❌ Evite genéricas: `fazer`, `criar`, `usar`

---

## 🚀 TESTAR AGORA

```powershell
# Terminal 1: Reinicie a aplicação
.\mvnw.cmd spring-boot:run

# Terminal 2: Execute o teste
.\test-keywords-manuais.ps1
```

---

## 🔍 VERIFICAR LOGS

Procure por:
```
🧠 Busca inteligente com keywords fornecidas: [SOLID, design] → X memórias
```

---

## ✅ CHECKLIST

- [x] Campo `keywords` adicionado ao ChatRequest
- [x] Keywords MANUAIS (você envia)
- [x] Separadas por espaço
- [x] Limite de 5 keywords
- [x] Fallback para busca normal
- [x] Compatível com frontend antigo
- [x] Código compilado
- [x] Documentação criada
- [x] Script de teste pronto

---

## 📚 ARQUIVOS

1. **KEYWORDS_MANUAIS.md** ← Documentação completa
2. **test-keywords-manuais.ps1** ← Script de teste

---

**Status:** ✅ **PRONTO!**  
**Mudança:** Keywords agora são **MANUAIS** (você controla)  
**Compatibilidade:** ✅ Frontend antigo funciona (keywords é opcional)

