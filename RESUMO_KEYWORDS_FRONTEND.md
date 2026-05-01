# ⚡ RESUMO RÁPIDO - Keywords para Front-end

## 🎯 O QUE MUDOU

Adicionado campo **`keywords`** (opcional) no request de chat.

---

## 📝 NOVO REQUEST

```json
POST /chat
{
  "subject": "java",
  "question": "Como aplicar SOLID?",
  "keywords": "SOLID design"  ← NOVO (opcional)
}
```

---

## 💻 CÓDIGO (React)

```javascript
const body = {
  subject,
  question,
  ...(keywords && { keywords }) // Só envia se preenchido
};

fetch('/chat', {
  method: 'POST',
  body: JSON.stringify(body),
  headers: { 'Content-Type': 'application/json' }
});
```

---

## 🎨 UI SUGERIDA

```
┌────────────────────────────────────┐
│ Assunto: [java          ▼]        │
│                                    │
│ Pergunta:                          │
│ ┌────────────────────────────────┐ │
│ │ Como aplicar SOLID?            │ │
│ └────────────────────────────────┘ │
│                                    │
│ Keywords (opcional):               │
│ ┌────────────────────────────────┐ │
│ │ SOLID design padrões           │ │
│ └────────────────────────────────┘ │
│ 💡 Separe por espaço (max 5)      │
│                                    │
│            [Enviar]                │
└────────────────────────────────────┘
```

---

## ✅ REGRAS

| Item | Valor |
|------|-------|
| **Tipo** | `string` |
| **Obrigatório** | ❌ Não (opcional) |
| **Separador** | Espaço |
| **Limite** | 5 keywords |
| **Exemplo** | `"SOLID design padrões"` |
| **Compatibilidade** | 100% retrocompatível |

---

## 🔄 COMPORTAMENTO

- **COM keywords:** Busca específica (contexto relevante)
- **SEM keywords:** Busca normal (como antes)
- **Fallback:** Se não encontrar, usa busca normal

---

## 📊 EXEMPLOS

### **Exemplo 1: Com keywords**
```json
{
  "subject": "java",
  "question": "Como implementar?",
  "keywords": "Singleton Pattern Factory"
}
```
**Resultado:** IA tem contexto sobre esses design patterns

### **Exemplo 2: Sem keywords**
```json
{
  "subject": "python",
  "question": "O que é list comprehension?"
}
```
**Resultado:** Funciona normalmente (compatível)

---

## 📚 DOCUMENTAÇÃO COMPLETA

Leia: **RELATORIO_FRONTEND_KEYWORDS.md** (28 páginas)

---

## ✅ CHECKLIST

- [ ] Adicionar campo `keywords` (opcional)
- [ ] Enviar keywords só se preenchido
- [ ] Adicionar hint/tooltip
- [ ] Testar com e sem keywords

---

**Status:** ✅ Pronto para implementar  
**Compatibilidade:** ✅ 100% (código antigo funciona)  
**Breaking changes:** ❌ Nenhum

